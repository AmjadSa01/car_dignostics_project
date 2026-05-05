<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\AiDiagnosis;
use App\Models\Alert;
use App\Models\DtcCode;
use App\Models\Malfunction;
use App\Models\Vehicle;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;

/**
 * AI prediction endpoint — replaces the external Python/Flask service.
 *
 * POST /api/ai/predict
 *
 * Accepts one OBD reading per call.  Readings are buffered in the Laravel
 * cache (per vehicle).  Once 5 readings have been collected the engine runs
 * rule-based diagnosis, persists the result to the database, and returns a
 * "ready" response identical to the former Python service's contract.
 *
 * Response while collecting (readings 1–4):
 *   { "status": "collecting", "readings_collected": N, "diagnosis": null }
 *
 * Response when window is complete (reading 5):
 *   { "status": "ready", "readings_collected": 5,
 *     "diagnosis": "...", "confidence": 0.87,
 *     "alert_required": true|false, "alert_type": "..." | null }
 */
class AiPredictController extends Controller
{
    private const WINDOW_SIZE = 5;

    // ── Diagnosis rules ───────────────────────────────────────────────────────
    // Returns array of [alert_type, diagnosis_text, severity, is_alert, callable].
    // Defined as a method because PHP does not allow closures in class constants.
    private function rules(): array
    {
        return [
            [
                'ENGINE_OVERHEAT',
                'Engine overheating detected — coolant temperature critical',
                'critical',
                true,
                fn(array $r) => ($r['ENGINE_COOLANT_TEMP'] ?? 0) > 105,
            ],
            [
                'LOW_OIL_PRESSURE',
                'Low oil pressure detected — risk of engine damage',
                'critical',
                true,
                fn(array $r) => ($r['OIL_PRESSURE_PSI'] ?? 9999) > 0
                             && ($r['OIL_PRESSURE_PSI'] ?? 9999) < 15,
            ],
            [
                'BATTERY_ISSUE',
                'Battery or charging system fault — voltage too low',
                'high',
                true,
                fn(array $r) => ($r['BATTERY_VOLTAGE'] ?? 9999) > 0
                             && ($r['BATTERY_VOLTAGE'] ?? 9999) < 11.5,
            ],
            [
                'OVER_REV',
                'Engine over-rev condition detected',
                'high',
                true,
                fn(array $r) => ($r['ENGINE_RPM'] ?? 0) > 6500,
            ],
            [
                'HIGH_COOLANT_TEMP',
                'Engine running hot — coolant temperature elevated',
                'medium',
                false,
                fn(array $r) => ($r['ENGINE_COOLANT_TEMP'] ?? 0) > 95
                             && ($r['ENGINE_COOLANT_TEMP'] ?? 0) <= 105,
            ],
            [
                'EXCESSIVE_FUEL',
                'Excessive fuel consumption detected',
                'low',
                false,
                fn(array $r) => ($r['FUEL_CONSUMPTION'] ?? 0) > 20,
            ],
        ];
    }

    // ── Handler ───────────────────────────────────────────────────────────────

    public function predict(Request $request): JsonResponse
    {
        $vehicleId = (int) $request->input('vehicle_id');
        $reading   = $request->input('reading', []);

        // Verify the vehicle belongs to the authenticated user.
        $vehicle = Vehicle::where('id', $vehicleId)
                          ->where('owner_user_id', $request->user()->id)
                          ->first();

        if (!$vehicle) {
            return response()->json([
                'status'             => 'collecting',
                'readings_collected' => 0,
                'diagnosis'          => null,
            ]);
        }

        $cacheKey = "obd_buffer_{$vehicle->id}";
        $buffer   = Cache::get($cacheKey, []);

        $buffer[] = $reading;
        $count    = count($buffer);

        if ($count < self::WINDOW_SIZE) {
            Cache::put($cacheKey, $buffer, now()->addMinutes(30));

            return response()->json([
                'status'             => 'collecting',
                'readings_collected' => $count,
                'diagnosis'          => null,
            ]);
        }

        // Window complete — diagnose and clear buffer.
        Cache::forget($cacheKey);

        $window = array_slice($buffer, -self::WINDOW_SIZE);
        $result = $this->diagnose($window);

        // Persist to database.
        $dtc       = $this->dtcFor($result['alert_type']);
        $diagnosis = $this->saveDiagnosis($vehicle, $result);
        $this->linkDiagnosisDtc($diagnosis, $dtc);

        if ($result['alert_required']) {
            $malfunction = $this->saveMalfunction($vehicle, $diagnosis, $result);
            $this->saveAlert(
                $vehicle,
                $vehicle->owner_user_id,
                $diagnosis,
                $malfunction,
                $result,
                $dtc
            );
        }

        return response()->json([
            'status'             => 'ready',
            'readings_collected' => self::WINDOW_SIZE,
            'diagnosis'          => $result['diagnosis'],
            'confidence'         => $result['confidence'],
            'alert_required'     => $result['alert_required'],
            'alert_type'         => $result['alert_type'],
        ]);
    }

    // ── Save-only endpoint (used when diagnosis is computed externally) ───────
    //
    // POST /api/ai/save-result
    // Body: {
    //   vehicle_id:     int|null,   // optional — if absent, rows are saved
    //                                // with vehicle_id = NULL
    //   diagnosis:      string,
    //   confidence:     float|null,
    //   alert_required: bool,
    //   alert_type:     string|null,
    //   explanation:    string|null,
    // }
    public function saveResult(Request $request): JsonResponse
    {
        $data = $request->validate([
            'vehicle_id'     => 'nullable|integer',
            'diagnosis'      => 'required|string',
            'confidence'     => 'nullable|numeric',
            'alert_required' => 'required|boolean',
            'alert_type'     => 'nullable|string',
            'explanation'    => 'nullable|string',
        ]);

        $vehicle = null;
        if (!empty($data['vehicle_id'])) {
            $vehicle = Vehicle::where('id', $data['vehicle_id'])
                              ->where('owner_user_id', $request->user()->id)
                              ->first();
            // If a vehicle_id was supplied but doesn't belong to the user,
            // we silently fall back to a NULL vehicle reference rather than
            // refusing to save — caller wants the data persisted.
        }

        $result = [
            'diagnosis'      => $data['explanation'] ?? $data['diagnosis'],
            'severity'       => $this->severityFor(
                $data['alert_type']     ?? null,
                $data['alert_required']
            ),
            'confidence'     => $data['confidence']     ?? null,
            'alert_required' => $data['alert_required'],
            'alert_type'     => $data['alert_type']     ?? null,
        ];

        $dtc = $this->dtcFor($result['alert_type']);

        $diagnosis = $this->saveDiagnosis($vehicle, $result);
        $this->linkDiagnosisDtc($diagnosis, $dtc);

        $alertId = null;
        if ($result['alert_required'] && $result['alert_type']) {
            $malfunction = $this->saveMalfunction($vehicle, $diagnosis, $result);
            $alert       = $this->saveAlert(
                $vehicle,
                $request->user()->id,
                $diagnosis,
                $malfunction,
                $result,
                $dtc
            );
            $alertId = $alert->id;
        }

        return response()->json([
            'saved'        => true,
            'diagnosis_id' => $diagnosis->id,
            'alert_id'     => $alertId,
            'dtc_code'     => $dtc?->code,
        ]);
    }

    private function linkDiagnosisDtc(AiDiagnosis $diagnosis, ?DtcCode $dtc): void
    {
        if (!$dtc) return;
        // diagnosis_dtc_map has a unique(diagnosis_id, dtc_code_id) constraint,
        // so syncWithoutDetaching keeps the call idempotent.
        $diagnosis->dtcCodes()->syncWithoutDetaching([
            $dtc->id => ['is_primary_cause' => 1],
        ]);
    }

    /**
     * Maps the diagnosis engine's internal alert_type to a standard OBD-II
     * P-code. Codes are seeded in DtcCodeSeeder; this map must stay in sync.
     */
    private const DTC_FOR_ALERT_TYPE = [
        'ENGINE_OVERHEAT'         => 'P0217',
        'LOW_OIL_PRESSURE'        => 'P0521',
        'BATTERY_ISSUE'           => 'P0562',
        'OVER_REV'                => 'P0219',
        'HIGH_COOLANT_TEMP'       => 'P0118',
        'EXCESSIVE_FUEL'          => 'P0172',
        'O2_SENSOR_SLOW_RESPONSE' => 'P0133',
    ];

    private function dtcFor(?string $alertType): ?DtcCode
    {
        if (!$alertType || !isset(self::DTC_FOR_ALERT_TYPE[$alertType])) {
            return null;
        }
        return DtcCode::where('code', self::DTC_FOR_ALERT_TYPE[$alertType])->first();
    }

    private function severityFor(?string $alertType, bool $alertRequired): string
    {
        if (!$alertRequired) {
            return 'low';
        }
        return match ($alertType) {
            'ENGINE_OVERHEAT', 'LOW_OIL_PRESSURE'                 => 'critical',
            'BATTERY_ISSUE', 'OVER_REV', 'O2_SENSOR_SLOW_RESPONSE' => 'high',
            'HIGH_COOLANT_TEMP'                                    => 'medium',
            'EXCESSIVE_FUEL'                                       => 'low',
            default                                                => 'high',
        };
    }

    // ── Diagnosis engine ──────────────────────────────────────────────────────

    private function diagnose(array $readings): array
    {
        $avg = $this->average($readings);

        foreach ($this->rules() as [$alertType, $text, $severity, $isAlert, $check]) {
            if ($check($avg)) {
                // Confidence = fraction of readings in the window that triggered
                // this rule, scaled to a 0.80–0.95 range.
                $triggered  = count(array_filter($readings, $check));
                $confidence = round(0.80 + 0.15 * ($triggered / self::WINDOW_SIZE), 2);

                return [
                    'diagnosis'      => $text,
                    'severity'       => $severity,
                    'confidence'     => $confidence,
                    'alert_required' => $isAlert,
                    'alert_type'     => $isAlert ? $alertType : null,
                ];
            }
        }

        return [
            'diagnosis'      => 'All systems normal',
            'severity'       => 'low',
            'confidence'     => 0.93,
            'alert_required' => false,
            'alert_type'     => null,
        ];
    }

    private function average(array $readings): array
    {
        $keys = [
            'ENGINE_RPM', 'SPEED', 'ENGINE_COOLANT_TEMP',
            'OIL_PRESSURE_PSI', 'BATTERY_VOLTAGE', 'FUEL_CONSUMPTION',
        ];

        $avg = [];
        foreach ($keys as $k) {
            $vals = array_filter(
                array_map(fn($r) => $r[$k] ?? null, $readings),
                fn($v) => $v !== null
            );
            if ($vals) {
                $avg[$k] = array_sum($vals) / count($vals);
            }
        }
        return $avg;
    }

    // ── Persistence ───────────────────────────────────────────────────────────

    private function saveDiagnosis(?Vehicle $vehicle, array $result): AiDiagnosis
    {
        return AiDiagnosis::create([
            'vehicle_id'       => $vehicle?->id,
            'model_name'       => 'rule-based-v1',
            'model_version'    => '1.0',
            'diagnosis_summary'=> $result['diagnosis'],
            'diagnosis_details'=> $result['diagnosis'],
            'severity'         => $result['severity'],
            'confidence_score' => $result['confidence'],
            'diagnosed_at'     => now(),
        ]);
    }

    private function saveMalfunction(
        ?Vehicle    $vehicle,
        AiDiagnosis $diagnosis,
        array       $result
    ): Malfunction {
        return Malfunction::create([
            'vehicle_id'  => $vehicle?->id,
            'diagnosis_id'=> $diagnosis->id,
            'title'       => $result['alert_type'],
            'description' => $result['diagnosis'],
            'severity'    => $result['severity'],
            'status'      => 'active',
            'detected_at' => now(),
        ]);
    }

    // The legacy /ai/predict path always has a Vehicle, so it passes
    // $vehicle->owner_user_id; the new /ai/save-result path passes the
    // authenticated user's id explicitly so the alert is still owned even
    // when no vehicle is associated.
    private function saveAlert(
        ?Vehicle     $vehicle,
        int          $userId,
        AiDiagnosis  $diagnosis,
        Malfunction  $malfunction,
        array        $result,
        ?DtcCode     $dtc = null
    ): Alert {
        return Alert::create([
            'user_id'       => $userId,
            'vehicle_id'    => $vehicle?->id,
            'malfunction_id'=> $malfunction->id,
            'diagnosis_id'  => $diagnosis->id,
            'alert_type'    => 'malfunction',
            'dtc_code'      => $dtc?->code,
            'dtc_code_id'   => $dtc?->id,
            'severity'      => $result['severity'],
            'title'         => str_replace('_', ' ', $result['alert_type']),
            'message'       => $result['diagnosis'],
            'is_read'       => false,
            'raised_at'     => now(),
        ]);
    }
}
