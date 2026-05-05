<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\AiDiagnosis;
use App\Models\Vehicle;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class DiagnosisController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $vehicleIds = Vehicle::where('owner_user_id', $request->user()->id)->pluck('id');

        $diagnoses = AiDiagnosis::whereIn('vehicle_id', $vehicleIds)
                                ->with(['dtcCodes', 'vehicle'])
                                ->latest('diagnosed_at')
                                ->get();

        return response()->json(['data' => $diagnoses]);
    }

    public function show(Request $request, int $id): JsonResponse
    {
        $vehicleIds = Vehicle::where('owner_user_id', $request->user()->id)->pluck('id');

        $diagnosis = AiDiagnosis::whereIn('vehicle_id', $vehicleIds)
                                ->with(['dtcCodes', 'vehicle', 'malfunctions'])
                                ->findOrFail($id);

        return response()->json(['data' => $diagnosis]);
    }
}
