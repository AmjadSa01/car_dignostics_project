<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Malfunction extends Model
{
    protected $fillable = [
        'vehicle_id',
        'diagnosis_id',
        'title',
        'description',
        'severity',
        'status',
        'detected_at',
        'resolved_at',
    ];

    protected function casts(): array
    {
        return [
            'detected_at' => 'datetime',
            'resolved_at' => 'datetime',
        ];
    }

    public function vehicle()
    {
        return $this->belongsTo(Vehicle::class);
    }

    public function diagnosis()
    {
        return $this->belongsTo(AiDiagnosis::class, 'diagnosis_id');
    }

    public function alerts()
    {
        return $this->hasMany(Alert::class);
    }
}
