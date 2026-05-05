<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Models\Alert;
use Illuminate\Http\JsonResponse;

class AdminAlertController extends Controller
{
    public function index(): JsonResponse
    {
        $alerts = Alert::with(['user', 'vehicle', 'malfunction'])
                       ->latest('raised_at')
                       ->get()
                       ->map(fn ($a) => [
                           'id'          => $a->id,
                           'title'       => $a->title,
                           'message'     => $a->message,
                           'alert_type'  => $a->alert_type,
                           'severity'    => $a->severity,
                           'is_read'     => $a->is_read,
                           'raised_at'   => $a->raised_at?->toIso8601String(),
                           'user'        => $a->user ? [
                               'id'        => $a->user->id,
                               'full_name' => $a->user->full_name,
                               'email'     => $a->user->email,
                           ] : null,
                           'vehicle'     => $a->vehicle ? [
                               'id'       => $a->vehicle->id,
                               'nickname' => $a->vehicle->nickname,
                               'make'     => $a->vehicle->make,
                               'model'    => $a->vehicle->model,
                           ] : null,
                       ]);

        return response()->json(['data' => $alerts]);
    }
}
