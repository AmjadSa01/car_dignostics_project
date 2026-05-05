<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Alert extends Model
{
    // alerts table has created_at but no updated_at
    const UPDATED_AT = null;

    protected $fillable = [
        'user_id',
        'vehicle_id',
        'malfunction_id',
        'diagnosis_id',
        'alert_type',
        'dtc_code',
        'dtc_code_id',
        'severity',
        'title',
        'message',
        'is_read',
        'raised_at',
        'acknowledged_at',
    ];

    protected function casts(): array
    {
        return [
            'is_read'         => 'boolean',
            'raised_at'       => 'datetime',
            'acknowledged_at' => 'datetime',
        ];
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function vehicle()
    {
        return $this->belongsTo(Vehicle::class);
    }

    public function malfunction()
    {
        return $this->belongsTo(Malfunction::class);
    }

    public function diagnosis()
    {
        return $this->belongsTo(AiDiagnosis::class, 'diagnosis_id');
    }

    public function dtcCode()
    {
        return $this->belongsTo(DtcCode::class, 'dtc_code_id');
    }
}
