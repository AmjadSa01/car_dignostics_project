<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Malfunction;
use App\Models\Vehicle;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class MalfunctionController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $vehicleIds = Vehicle::where('owner_user_id', $request->user()->id)->pluck('id');

        $malfunctions = Malfunction::whereIn('vehicle_id', $vehicleIds)
                                   ->with('vehicle')
                                   ->latest('detected_at')
                                   ->get();

        return response()->json(['data' => $malfunctions]);
    }

    public function show(Request $request, int $id): JsonResponse
    {
        $vehicleIds = Vehicle::where('owner_user_id', $request->user()->id)->pluck('id');

        $malfunction = Malfunction::whereIn('vehicle_id', $vehicleIds)
                                  ->with(['vehicle', 'diagnosis'])
                                  ->findOrFail($id);

        return response()->json(['data' => $malfunction]);
    }
}
