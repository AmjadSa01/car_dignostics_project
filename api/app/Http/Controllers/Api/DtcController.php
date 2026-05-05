<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\DtcCode;
use App\Models\DtcCodeTranslation;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class DtcController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $lang  = $request->query('lang', 'en');
        $codes = DtcCode::with([
            'translations' => fn ($q) => $q->where('language_code', $lang),
        ])->get();

        return response()->json([
            'data' => $codes->map(fn ($c) => $this->format($c, $lang)),
        ]);
    }

    public function show(Request $request, string $code): JsonResponse
    {
        $lang = $request->query('lang', 'en');
        $dtc  = DtcCode::where('code', $code)
                       ->with([
                           'translations' => fn ($q) => $q->where('language_code', $lang),
                       ])
                       ->firstOrFail();

        return response()->json(['data' => $this->format($dtc, $lang)]);
    }

    private function format(DtcCode $c, string $lang): array
    {
        $t = $c->translationFor($lang);

        return [
            'id'                 => $c->id,
            'code'               => $c->code,
            'title'              => $t?->title              ?? $c->default_title,
            'description'        => $t?->description        ?? $c->default_description,
            'recommended_action' => $t?->recommended_action ?? $c->default_recommended_action,
            'severity'           => $c->default_severity,
        ];
    }
}
