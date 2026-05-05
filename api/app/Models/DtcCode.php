<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class DtcCode extends Model
{
    protected $fillable = [
        'code',
        'default_title',
        'default_description',
        'default_recommended_action',
        'default_severity',
    ];

    public function translations()
    {
        return $this->hasMany(DtcCodeTranslation::class, 'dtc_code_id');
    }

    public function translationFor(string $lang): ?DtcCodeTranslation
    {
        return $this->translations->firstWhere('language_code', $lang);
    }
}
