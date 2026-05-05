<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Vehicle;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class VehicleController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $vehicles = Vehicle::where('owner_user_id', $request->user()->id)->get();

        return response()->json(['data' => $vehicles]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'vin'        => 'nullable|string|max:32|unique:vehicles,vin',
            'nickname'   => 'nullable|string|max:80',
            'make'       => 'nullable|string|max:60',
            'model'      => 'nullable|string|max:60',
            'model_year' => 'nullable|integer|min:1900|max:2099',
            'fuel_type'  => 'nullable|string|max:30',
        ]);

        $data['owner_user_id'] = $request->user()->id;
        $vehicle = Vehicle::create($data);

        return response()->json(['message' => 'Vehicle added', 'data' => $vehicle], 201);
    }

    public function show(Request $request, int $id): JsonResponse
    {
        $vehicle = Vehicle::where('id', $id)
                          ->where('owner_user_id', $request->user()->id)
                          ->firstOrFail();

        return response()->json(['data' => $vehicle]);
    }

    public function update(Request $request, int $id): JsonResponse
    {
        $vehicle = Vehicle::where('id', $id)
                          ->where('owner_user_id', $request->user()->id)
                          ->firstOrFail();

        $data = $request->validate([
            'nickname'   => 'sometimes|nullable|string|max:80',
            'make'       => 'sometimes|nullable|string|max:60',
            'model'      => 'sometimes|nullable|string|max:60',
            'model_year' => 'sometimes|nullable|integer|min:1900|max:2099',
            'fuel_type'  => 'sometimes|nullable|string|max:30',
        ]);

        $vehicle->update($data);

        return response()->json(['message' => 'Vehicle updated', 'data' => $vehicle->fresh()]);
    }
}
