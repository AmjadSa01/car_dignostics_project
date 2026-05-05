<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Models\AdminAuditLog;
use App\Models\Role;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rules\Password;

class AdminUserController extends Controller
{
    public function index(): JsonResponse
    {
        $users = User::with('role')
                     ->whereHas('role', fn ($q) => $q->where('code', 'owner'))
                     ->where('account_status', '!=', 'deleted')
                     ->get()
                     ->map(fn ($u) => $this->format($u));

        return response()->json(['data' => $users]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'full_name' => 'required|string|max:120',
            'phone'     => 'nullable|string|max:30',
            'email'     => 'required|email|unique:users,email',
            'password'  => ['required', Password::min(8)->mixedCase()->numbers()],
        ]);

        $ownerRole = Role::where('code', 'owner')->firstOrFail();

        $user = User::create([
            'role_id'       => $ownerRole->id,
            'full_name'     => $data['full_name'],
            'phone'         => $data['phone'] ?? null,
            'email'         => $data['email'],
            'password_hash' => Hash::make($data['password']),
        ]);

        $this->audit($request->user(), 'create_user', 'user', $user->id, ['email' => $data['email']]);

        return response()->json([
            'message' => 'User created',
            'data'    => $this->format($user->load('role')),
        ], 201);
    }

    public function show(int $id): JsonResponse
    {
        $user = User::with('role')->findOrFail($id);

        return response()->json(['data' => $this->format($user)]);
    }

    public function update(Request $request, int $id): JsonResponse
    {
        $user = User::findOrFail($id);

        $data = $request->validate([
            'full_name'      => 'sometimes|string|max:120',
            'phone'          => 'sometimes|nullable|string|max:30',
            'email'          => 'sometimes|email|unique:users,email,'.$id,
            'account_status' => 'sometimes|in:active,suspended',
        ]);

        $user->update($data);
        $this->audit($request->user(), 'update_user', 'user', $id, $data);

        return response()->json([
            'message' => 'User updated',
            'data'    => $this->format($user->fresh()->load('role')),
        ]);
    }

    public function destroy(Request $request, int $id): JsonResponse
    {
        $user = User::findOrFail($id);
        $user->update(['account_status' => 'deleted', 'deleted_at' => now()]);
        $user->tokens()->delete();

        $this->audit($request->user(), 'delete_user', 'user', $id, []);

        return response()->json(['message' => 'User deleted']);
    }

    private function format(User $u): array
    {
        return [
            'id'             => $u->id,
            'full_name'      => $u->full_name,
            'email'          => $u->email,
            'phone'          => $u->phone,
            'role'           => optional($u->role)->code,
            'account_status' => $u->account_status,
            'last_login_at'  => $u->last_login_at?->toIso8601String(),
            'created_at'     => $u->created_at?->toIso8601String(),
        ];
    }

    private function audit(User $admin, string $action, string $targetType, ?int $targetId, array $payload): void
    {
        AdminAuditLog::create([
            'admin_user_id' => $admin->id,
            'action_type'   => $action,
            'target_type'   => $targetType,
            'target_id'     => $targetId,
            'payload'       => $payload,
        ]);
    }
}
