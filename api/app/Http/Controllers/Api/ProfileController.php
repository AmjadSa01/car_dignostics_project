<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ProfileController extends Controller
{
    public function show(Request $request): JsonResponse
    {
        return response()->json([
            'data' => $this->formatUser($request->user()->load('role')),
        ]);
    }

    public function update(Request $request): JsonResponse
    {
        $user = $request->user();

        $data = $request->validate([
            'full_name'          => 'sometimes|string|max:120',
            'phone'              => 'sometimes|nullable|string|max:30',
            'preferred_language' => 'sometimes|string|max:8',
            'theme_preference'   => 'sometimes|string|max:16',
        ]);

        $user->update($data);

        return response()->json([
            'message' => 'Profile updated',
            'data'    => $this->formatUser($user->fresh()->load('role')),
        ]);
    }

    public function destroy(Request $request): JsonResponse
    {
        $user = $request->user();
        $user->update([
            'account_status' => 'deleted',
            'deleted_at'     => now(),
        ]);
        $user->tokens()->delete();

        return response()->json(['message' => 'Account deleted']);
    }

    private function formatUser($user): array
    {
        return [
            'id'                 => $user->id,
            'full_name'          => $user->full_name,
            'email'              => $user->email,
            'phone'              => $user->phone,
            'role'               => optional($user->role)->code,
            'preferred_language' => $user->preferred_language,
            'theme_preference'   => $user->theme_preference,
            'account_status'     => $user->account_status,
        ];
    }
}
