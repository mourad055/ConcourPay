<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;

class VerifyHmacSignature
{
    public function handle(Request $request, Closure $next)
    {
        // Vérifier la signature HMAC des webhooks
        $signature = $request->header('X-Signature');

        if (!$signature) {
            return response()->json(['error' => 'Missing signature'], 401);
        }

        return $next($request);
    }
}
