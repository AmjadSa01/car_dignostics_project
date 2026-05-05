<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Alert;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class AlertController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $alerts = Alert::where('user_id', $request->user()->id)
                       ->with(['vehicle', 'dtcCode'])
                       ->latest('raised_at')
                       ->get();

        return response()->json(['data' => $alerts]);
    }

    public function markRead(Request $request, int $id): JsonResponse
    {
        $alert = Alert::where('id', $id)
                      ->where('user_id', $request->user()->id)
                      ->firstOrFail();

        $alert->update(['is_read' => true, 'acknowledged_at' => now()]);

        return response()->json(['message' => 'Alert marked as read', 'data' => $alert->fresh()]);
    }

    public function markAllRead(Request $request): JsonResponse
    {
        Alert::where('user_id', $request->user()->id)
             ->where('is_read', false)
             ->update(['is_read' => true, 'acknowledged_at' => now()]);

        return response()->json(['message' => 'All alerts marked as read']);
    }
}
