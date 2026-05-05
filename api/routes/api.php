<?php

use App\Http\Controllers\Api\AiPredictController;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\ProfileController;
use App\Http\Controllers\Api\VehicleController;
use App\Http\Controllers\Api\ObdController;
use App\Http\Controllers\Api\DtcController;
use App\Http\Controllers\Api\DiagnosisController;
use App\Http\Controllers\Api\MalfunctionController;
use App\Http\Controllers\Api\AlertController;
use App\Http\Controllers\Api\Admin\AdminUserController;
use App\Http\Controllers\Api\Admin\AdminAlertController;
use App\Http\Controllers\Api\Admin\AdminMalfunctionController;
use App\Http\Controllers\Api\Admin\AdminDtcController;
use Illuminate\Support\Facades\Route;

// ── Public ───────────────────────────────────────────────────────────────────
Route::prefix('auth')->group(function () {
    Route::post('register',        [AuthController::class, 'register']);
    Route::post('login',           [AuthController::class, 'login']);
    Route::post('forgot-password', [AuthController::class, 'forgotPassword']);
});

// ── Authenticated ─────────────────────────────────────────────────────────────
Route::middleware('auth:sanctum')->group(function () {
    Route::post('auth/logout', [AuthController::class, 'logout']);

    // Profile (any authenticated user)
    Route::get('profile',    [ProfileController::class, 'show']);
    Route::put('profile',    [ProfileController::class, 'update']);
    Route::delete('profile', [ProfileController::class, 'destroy']);

    // AI prediction (owner only — accepts one OBD reading, returns diagnosis after 5)
    Route::post('ai/predict', [AiPredictController::class, 'predict'])
         ->middleware('role:owner');

    // Persist a diagnosis result computed by the external Python AI service.
    // vehicle_id is optional — rows are saved with NULL when omitted.
    Route::post('ai/save-result', [AiPredictController::class, 'saveResult'])
         ->middleware('role:owner');

    // Owner routes
    Route::middleware('role:owner')->group(function () {
        // Vehicles
        Route::get('vehicles',       [VehicleController::class, 'index']);
        Route::post('vehicles',      [VehicleController::class, 'store']);
        Route::get('vehicles/{id}',  [VehicleController::class, 'show']);
        Route::put('vehicles/{id}',  [VehicleController::class, 'update']);

        // OBD devices & sessions
        Route::get('obd/devices',           [ObdController::class, 'listDevices']);
        Route::post('obd/devices',          [ObdController::class, 'registerDevice']);
        Route::put('obd/devices/{id}',      [ObdController::class, 'updateDevice']);
        Route::post('obd/sessions/start',   [ObdController::class, 'startSession']);
        Route::put('obd/sessions/{id}/end', [ObdController::class, 'endSession']);
        Route::post('obd/readings',         [ObdController::class, 'storeReading']);
        Route::get('obd/readings/latest',   [ObdController::class, 'latestReading']);

        // DTC codes
        Route::get('dtc-codes',        [DtcController::class, 'index']);
        Route::get('dtc-codes/{code}', [DtcController::class, 'show']);

        // Diagnoses
        Route::get('diagnoses',      [DiagnosisController::class, 'index']);
        Route::get('diagnoses/{id}', [DiagnosisController::class, 'show']);

        // Malfunctions
        Route::get('malfunctions',      [MalfunctionController::class, 'index']);
        Route::get('malfunctions/{id}', [MalfunctionController::class, 'show']);

        // Alerts
        Route::get('alerts',           [AlertController::class, 'index']);
        Route::put('alerts/read-all',  [AlertController::class, 'markAllRead']);
        Route::put('alerts/{id}/read', [AlertController::class, 'markRead']);
    });

    // Admin routes
    Route::middleware('role:admin')->prefix('admin')->group(function () {
        Route::get('users',        [AdminUserController::class, 'index']);
        Route::post('users',       [AdminUserController::class, 'store']);
        Route::get('users/{id}',   [AdminUserController::class, 'show']);
        Route::put('users/{id}',   [AdminUserController::class, 'update']);
        Route::delete('users/{id}',[AdminUserController::class, 'destroy']);

        Route::get('alerts',       [AdminAlertController::class, 'index']);
        Route::get('malfunctions', [AdminMalfunctionController::class, 'index']);

        Route::get('dtc-codes',        [AdminDtcController::class, 'index']);
        Route::post('dtc-codes',       [AdminDtcController::class, 'store']);
        Route::put('dtc-codes/{id}',   [AdminDtcController::class, 'update']);
        Route::delete('dtc-codes/{id}',[AdminDtcController::class, 'destroy']);
    });
});
