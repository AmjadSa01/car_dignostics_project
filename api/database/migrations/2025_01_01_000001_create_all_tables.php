<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // ── roles ────────────────────────────────────────────────────────────
        Schema::create('roles', function (Blueprint $table) {
            $table->bigIncrements('id');
            $table->string('code', 32)->unique();
            $table->string('name', 64);
            $table->timestamps();
        });

        // ── users ────────────────────────────────────────────────────────────
        Schema::create('users', function (Blueprint $table) {
            $table->bigIncrements('id');
            $table->unsignedBigInteger('role_id');
            $table->string('full_name', 120);
            $table->string('phone', 30)->nullable();
            $table->string('email', 190)->unique();
            $table->string('password_hash', 255);
            $table->string('preferred_language', 8)->default('en');
            $table->string('theme_preference', 16)->default('light');
            $table->enum('account_status', ['active', 'suspended', 'deleted'])->default('active');
            $table->dateTime('last_login_at')->nullable();
            $table->timestamps();
            $table->dateTime('deleted_at')->nullable();
            $table->rememberToken();

            $table->foreign('role_id')->references('id')->on('roles');
        });

        // ── personal_access_tokens (Sanctum) ─────────────────────────────────
        Schema::create('personal_access_tokens', function (Blueprint $table) {
            $table->bigIncrements('id');
            $table->morphs('tokenable');
            $table->string('name');
            $table->string('token', 64)->unique();
            $table->text('abilities')->nullable();
            $table->timestamp('last_used_at')->nullable();
            $table->timestamp('expires_at')->nullable();
            $table->timestamps();
        });

        // ── vehicles ─────────────────────────────────────────────────────────
        Schema::create('vehicles', function (Blueprint $table) {
            $table->bigIncrements('id');
            $table->unsignedBigInteger('owner_user_id');
            $table->string('vin', 32)->nullable()->unique();
            $table->string('nickname', 80)->nullable();
            $table->string('make', 60)->nullable();
            $table->string('model', 60)->nullable();
            $table->smallInteger('model_year')->unsigned()->nullable();
            $table->string('fuel_type', 30)->nullable();
            $table->timestamps();

            $table->foreign('owner_user_id')->references('id')->on('users');
        });

        // ── obd_devices ───────────────────────────────────────────────────────
        Schema::create('obd_devices', function (Blueprint $table) {
            $table->bigIncrements('id');
            $table->unsignedBigInteger('owner_user_id');
            $table->unsignedBigInteger('vehicle_id')->nullable();
            $table->string('device_uid', 128)->unique();
            $table->string('display_name', 120);
            $table->enum('connection_type', ['bluetooth', 'wifi']);
            $table->string('mac_address', 32)->nullable();
            $table->string('ip_address', 45)->nullable();
            $table->string('firmware_version', 40)->nullable();
            $table->tinyInteger('is_active')->default(1);
            $table->dateTime('last_connected_at')->nullable();
            $table->timestamps();

            $table->foreign('owner_user_id')->references('id')->on('users');
            $table->foreign('vehicle_id')->references('id')->on('vehicles');
        });

        // ── obd_sessions ──────────────────────────────────────────────────────
        Schema::create('obd_sessions', function (Blueprint $table) {
            $table->bigIncrements('id');
            $table->unsignedBigInteger('vehicle_id');
            $table->unsignedBigInteger('obd_device_id');
            $table->dateTime('started_at');
            $table->dateTime('ended_at')->nullable();
            $table->enum('status', ['active', 'ended', 'failed'])->default('active');
            $table->timestamps();

            $table->index(['vehicle_id', 'started_at']);
            $table->foreign('vehicle_id')->references('id')->on('vehicles');
            $table->foreign('obd_device_id')->references('id')->on('obd_devices');
        });

        // ── obd_readings ──────────────────────────────────────────────────────
        Schema::create('obd_readings', function (Blueprint $table) {
            $table->bigIncrements('id');
            $table->unsignedBigInteger('session_id');
            $table->dateTime('captured_at');
            $table->unsignedInteger('rpm')->nullable();
            $table->decimal('engine_temperature_c', 6, 2)->nullable();
            $table->decimal('oil_pressure_psi', 8, 2)->nullable();
            $table->decimal('speed_kph', 7, 2)->nullable();
            $table->decimal('battery_voltage_v', 6, 2)->nullable();
            $table->decimal('fuel_consumption_l_per_100km', 7, 3)->nullable();
            $table->json('raw_payload')->nullable();
            $table->timestamp('created_at')->nullable();

            $table->index(['session_id', 'captured_at']);
            $table->foreign('session_id')->references('id')->on('obd_sessions');
        });

        // ── dtc_codes ─────────────────────────────────────────────────────────
        Schema::create('dtc_codes', function (Blueprint $table) {
            $table->bigIncrements('id');
            $table->string('code', 16)->unique();
            $table->string('default_title', 200);
            $table->text('default_description');
            $table->text('default_recommended_action')->nullable();
            $table->enum('default_severity', ['low', 'medium', 'high', 'critical'])->default('medium');
            $table->timestamps();
        });

        // ── dtc_code_translations ─────────────────────────────────────────────
        Schema::create('dtc_code_translations', function (Blueprint $table) {
            $table->bigIncrements('id');
            $table->unsignedBigInteger('dtc_code_id');
            $table->string('language_code', 8);
            $table->string('title', 200);
            $table->text('description');
            $table->text('recommended_action')->nullable();
            $table->timestamps();

            $table->unique(['dtc_code_id', 'language_code']);
            $table->foreign('dtc_code_id')->references('id')->on('dtc_codes');
        });

        // ── ai_diagnoses ──────────────────────────────────────────────────────
        Schema::create('ai_diagnoses', function (Blueprint $table) {
            $table->bigIncrements('id');
            $table->unsignedBigInteger('vehicle_id');
            $table->unsignedBigInteger('session_id')->nullable();
            $table->string('model_name', 120);
            $table->string('model_version', 60)->nullable();
            $table->text('diagnosis_summary');
            $table->text('diagnosis_details')->nullable();
            $table->enum('severity', ['low', 'medium', 'high', 'critical']);
            $table->decimal('confidence_score', 5, 4)->nullable();
            $table->dateTime('diagnosed_at');
            $table->timestamps();

            $table->index(['vehicle_id', 'diagnosed_at']);
            $table->foreign('vehicle_id')->references('id')->on('vehicles');
            $table->foreign('session_id')->references('id')->on('obd_sessions');
        });

        // ── diagnosis_dtc_map ─────────────────────────────────────────────────
        Schema::create('diagnosis_dtc_map', function (Blueprint $table) {
            $table->bigIncrements('id');
            $table->unsignedBigInteger('diagnosis_id');
            $table->unsignedBigInteger('dtc_code_id');
            $table->tinyInteger('is_primary_cause')->default(0);
            $table->string('note', 255)->nullable();
            $table->timestamp('created_at')->nullable();

            $table->unique(['diagnosis_id', 'dtc_code_id']);
            $table->foreign('diagnosis_id')->references('id')->on('ai_diagnoses');
            $table->foreign('dtc_code_id')->references('id')->on('dtc_codes');
        });

        // ── malfunctions ──────────────────────────────────────────────────────
        Schema::create('malfunctions', function (Blueprint $table) {
            $table->bigIncrements('id');
            $table->unsignedBigInteger('vehicle_id');
            $table->unsignedBigInteger('diagnosis_id')->nullable();
            $table->string('title', 200);
            $table->text('description')->nullable();
            $table->enum('severity', ['low', 'medium', 'high', 'critical']);
            $table->enum('status', ['active', 'resolved', 'ignored'])->default('active');
            $table->dateTime('detected_at');
            $table->dateTime('resolved_at')->nullable();
            $table->timestamps();

            $table->index(['vehicle_id', 'status']);
            $table->foreign('vehicle_id')->references('id')->on('vehicles');
            $table->foreign('diagnosis_id')->references('id')->on('ai_diagnoses');
        });

        // ── alerts ────────────────────────────────────────────────────────────
        Schema::create('alerts', function (Blueprint $table) {
            $table->bigIncrements('id');
            $table->unsignedBigInteger('user_id');
            $table->unsignedBigInteger('vehicle_id');
            $table->unsignedBigInteger('malfunction_id')->nullable();
            $table->unsignedBigInteger('diagnosis_id')->nullable();
            $table->enum('alert_type', ['system', 'malfunction', 'safety']);
            $table->enum('severity', ['low', 'medium', 'high', 'critical']);
            $table->string('title', 200);
            $table->text('message');
            $table->tinyInteger('is_read')->default(0);
            $table->dateTime('raised_at');
            $table->dateTime('acknowledged_at')->nullable();
            $table->timestamp('created_at')->nullable();

            $table->index(['user_id', 'raised_at']);
            $table->foreign('user_id')->references('id')->on('users');
            $table->foreign('vehicle_id')->references('id')->on('vehicles');
            $table->foreign('malfunction_id')->references('id')->on('malfunctions');
            $table->foreign('diagnosis_id')->references('id')->on('ai_diagnoses');
        });

        // ── admin_audit_logs ──────────────────────────────────────────────────
        Schema::create('admin_audit_logs', function (Blueprint $table) {
            $table->bigIncrements('id');
            $table->unsignedBigInteger('admin_user_id');
            $table->string('action_type', 80);
            $table->string('target_type', 80);
            $table->unsignedBigInteger('target_id')->nullable();
            $table->json('payload')->nullable();
            $table->timestamp('created_at')->nullable();

            $table->index(['admin_user_id', 'created_at']);
            $table->foreign('admin_user_id')->references('id')->on('users');
        });

        // ── cache ─────────────────────────────────────────────────────────────
        Schema::create('cache', function (Blueprint $table) {
            $table->string('key')->primary();
            $table->mediumText('value');
            $table->integer('expiration');
        });

        Schema::create('cache_locks', function (Blueprint $table) {
            $table->string('key')->primary();
            $table->string('owner');
            $table->integer('expiration');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('admin_audit_logs');
        Schema::dropIfExists('alerts');
        Schema::dropIfExists('malfunctions');
        Schema::dropIfExists('diagnosis_dtc_map');
        Schema::dropIfExists('ai_diagnoses');
        Schema::dropIfExists('dtc_code_translations');
        Schema::dropIfExists('dtc_codes');
        Schema::dropIfExists('obd_readings');
        Schema::dropIfExists('obd_sessions');
        Schema::dropIfExists('obd_devices');
        Schema::dropIfExists('vehicles');
        Schema::dropIfExists('personal_access_tokens');
        Schema::dropIfExists('users');
        Schema::dropIfExists('roles');
        Schema::dropIfExists('cache_locks');
        Schema::dropIfExists('cache');
    }
};
