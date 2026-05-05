<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ObdDevice;
use App\Models\ObdReading;
use App\Models\ObdSession;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ObdController extends Controller
{
    // ── Devices ───────────────────────────────────────────────────────────────

    public function listDevices(Request $request): JsonResponse
    {
        $devices = ObdDevice::where('owner_user_id', $request->user()->id)
                            ->where('is_active', true)
                            ->get();

        return response()->json(['data' => $devices]);
    }

    public function registerDevice(Request $request): JsonResponse
    {
        $data = $request->validate([
            'device_uid'       => 'required|string|max:128|unique:obd_devices,device_uid',
            'display_name'     => 'required|string|max:120',
            'connection_type'  => 'required|in:bluetooth,wifi',
            'vehicle_id'       => 'nullable|integer|exists:vehicles,id',
            'mac_address'      => 'nullable|string|max:32',
            'ip_address'       => 'nullable|string|max:45',
            'firmware_version' => 'nullable|string|max:40',
        ]);

        $data['owner_user_id'] = $request->user()->id;
        $device = ObdDevice::create($data);

        return response()->json(['message' => 'Device registered', 'data' => $device], 201);
    }

    public function updateDevice(Request $request, int $id): JsonResponse
    {
        $device = ObdDevice::where('id', $id)
                           ->where('owner_user_id', $request->user()->id)
                           ->firstOrFail();

        $data = $request->validate([
            'display_name' => 'sometimes|string|max:120',
            'vehicle_id'   => 'sometimes|nullable|integer|exists:vehicles,id',
            'is_active'    => 'sometimes|boolean',
        ]);

        $device->update($data);

        return response()->json(['message' => 'Device updated', 'data' => $device->fresh()]);
    }

    // ── Sessions ──────────────────────────────────────────────────────────────

    public function startSession(Request $request): JsonResponse
    {
        $data = $request->validate([
            'vehicle_id'    => 'required|integer|exists:vehicles,id',
            'obd_device_id' => 'required|integer|exists:obd_devices,id',
        ]);

        // End any existing active session for this vehicle
        ObdSession::where('vehicle_id', $data['vehicle_id'])
                  ->where('status', 'active')
                  ->update(['status' => 'ended', 'ended_at' => now()]);

        $session = ObdSession::create([
            'vehicle_id'    => $data['vehicle_id'],
            'obd_device_id' => $data['obd_device_id'],
            'started_at'    => now(),
            'status'        => 'active',
        ]);

        ObdDevice::where('id', $data['obd_device_id'])
                 ->update(['last_connected_at' => now()]);

        return response()->json(['message' => 'Session started', 'data' => $session], 201);
    }

    public function endSession(Request $request, int $id): JsonResponse
    {
        $session = ObdSession::findOrFail($id);
        $session->update(['status' => 'ended', 'ended_at' => now()]);

        return response()->json(['message' => 'Session ended', 'data' => $session->fresh()]);
    }

    // ── Readings ──────────────────────────────────────────────────────────────

    public function storeReading(Request $request): JsonResponse
    {
        $data = $request->validate([
            'session_id'                   => 'required|integer|exists:obd_sessions,id',
            'captured_at'                  => 'required|date',
            'rpm'                          => 'nullable|integer|min:0',
            'engine_temperature_c'         => 'nullable|numeric',
            'oil_pressure_psi'             => 'nullable|numeric',
            'speed_kph'                    => 'nullable|numeric|min:0',
            'battery_voltage_v'            => 'nullable|numeric',
            'fuel_consumption_l_per_100km' => 'nullable|numeric|min:0',
            'raw_payload'                  => 'nullable|array',
        ]);

        $reading = ObdReading::create($data);

        return response()->json(['message' => 'Reading saved', 'data' => $reading], 201);
    }

    public function latestReading(Request $request): JsonResponse
    {
        $vehicleId = $request->query('vehicle_id');

        $session = ObdSession::where('vehicle_id', $vehicleId)
                             ->where('status', 'active')
                             ->latest('started_at')
                             ->first();

        if (! $session) {
            return response()->json(['data' => null, 'message' => 'No active session']);
        }

        $reading = ObdReading::where('session_id', $session->id)
                             ->latest('captured_at')
                             ->first();

        return response()->json(['data' => $reading]);
    }
}
