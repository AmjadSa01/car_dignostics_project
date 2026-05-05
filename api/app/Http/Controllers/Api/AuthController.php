<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Role;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rules\Password;

class AuthController extends Controller
{
    public function register(Request $request): JsonResponse
    {
        $data = $request->validate([
            'full_name' => 'required|string|max:120',
            'phone'     => 'nullable|string|max:30',
            'email'     => 'required|email|unique:users,email',
            'password'  => ['required', 'confirmed',
                            Password::min(8)->mixedCase()->numbers()],
        ]);

        $ownerRole = Role::where('code', 'owner')->firstOrFail();

        $user = User::create([
            'role_id'       => $ownerRole->id,
            'full_name'     => $data['full_name'],
            'phone'         => $data['phone'] ?? null,
            'email'         => $data['email'],
            'password_hash' => Hash::make($data['password']),
        ]);

        $token = $user->createToken('api-token')->plainTextToken;

        return response()->json([
            'message' => 'Registration successful',
            'token'   => $token,
            'user'    => $this->formatUser($user->load('role')),
        ], 201);
    }

    public function login(Request $request): JsonResponse
    {
        $data = $request->validate([
            'email'    => 'required|email',
            'password' => 'required|string',
        ]);

        $user = User::where('email', $data['email'])
                    ->where('account_status', 'active')
                    ->with('role')
                    ->first();

        if (! $user || ! Hash::check($data['password'], $user->password_hash)) {
            return response()->json(['message' => 'Invalid credentials'], 401);
        }

        $user->update(['last_login_at' => now()]);
        $token = $user->createToken('api-token')->plainTextToken;

        return response()->json([
            'message' => 'Login successful',
            'token'   => $token,
            'user'    => $this->formatUser($user),
        ]);
    }

    public function logout(Request $request): JsonResponse
    {
        $request->user()->currentAccessToken()->delete();

        return response()->json(['message' => 'Logged out successfully']);
    }

    public function forgotPassword(Request $request): JsonResponse
    {
        $request->validate(['email' => 'required|email']);

        // Always return success (security best practice — don't reveal if email exists)
        return response()->json([
            'message' => 'If this email exists, a reset link has been sent.',
        ]);
    }

    private function formatUser(User $user): array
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
            'last_login_at'      => $user->last_login_at?->toIso8601String(),
        ];
    }
}
