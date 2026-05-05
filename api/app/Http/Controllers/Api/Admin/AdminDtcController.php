<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Models\DtcCode;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class AdminDtcController extends Controller
{
    public function index(): JsonResponse
    {
        return response()->json(['data' => DtcCode::with('translations')->get()]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'code'                       => 'required|string|max:16|unique:dtc_codes,code',
            'default_title'              => 'required|string|max:200',
            'default_description'        => 'required|string',
            'default_recommended_action' => 'nullable|string',
            'default_severity'           => 'required|in:low,medium,high,critical',
        ]);

        $dtc = DtcCode::create($data);

        return response()->json(['message' => 'DTC code added', 'data' => $dtc], 201);
    }

    public function update(Request $request, int $id): JsonResponse
    {
        $dtc  = DtcCode::findOrFail($id);
        $data = $request->validate([
            'default_title'              => 'sometimes|string|max:200',
            'default_description'        => 'sometimes|string',
            'default_recommended_action' => 'sometimes|nullable|string',
            'default_severity'           => 'sometimes|in:low,medium,high,critical',
        ]);

        $dtc->update($data);

        return response()->json(['message' => 'DTC code updated', 'data' => $dtc->fresh()]);
    }

    public function destroy(int $id): JsonResponse
    {
        DtcCode::findOrFail($id)->delete();

        return response()->json(['message' => 'DTC code deleted']);
    }
}
