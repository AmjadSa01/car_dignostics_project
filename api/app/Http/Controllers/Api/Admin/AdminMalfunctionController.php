<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Models\Malfunction;
use Illuminate\Http\JsonResponse;

class AdminMalfunctionController extends Controller
{
    public function index(): JsonResponse
    {
        $malfunctions = Malfunction::with(['vehicle', 'diagnosis'])
                                   ->latest('detected_at')
                                   ->get()
                                   ->map(fn ($m) => [
                                       'id'          => $m->id,
                                       'title'       => $m->title,
                                       'description' => $m->description,
                                       'severity'    => $m->severity,
                                       'status'      => $m->status,
                                       'detected_at' => $m->detected_at?->toIso8601String(),
                                       'resolved_at' => $m->resolved_at?->toIso8601String(),
                                       'vehicle'     => $m->vehicle ? [
                                           'id'       => $m->vehicle->id,
                                           'nickname' => $m->vehicle->nickname,
                                           'make'     => $m->vehicle->make,
                                           'model'    => $m->vehicle->model,
                                       ] : null,
                                   ]);

        return response()->json(['data' => $malfunctions]);
    }
}
