<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\Candidat;
use App\Http\Requests\Auth\RegisterRequest;
use App\Http\Requests\Auth\LoginRequest;
use App\Http\Resources\V1\CandidatResource;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;

class AuthController extends Controller
{
    public function register(RegisterRequest $request): JsonResponse
    {
        $candidat = Candidat::create([
            'nom'            => $request->nom,
            'prenoms'        => $request->prenoms,
            'date_naissance' => $request->date_naissance,
            'telephone'      => $request->telephone,
            'email'          => $request->email,
            'password'       => Hash::make($request->password),
        ]);

        $token = $candidat->createToken('auth_token')->plainTextToken;

        return response()->json([
            'success' => true,
            'message' => 'Inscription réussie.',
            'data'    => [
                'candidat'   => new CandidatResource($candidat),
                'token'      => $token,
                'token_type' => 'Bearer',
            ]
        ], 201);
    }

    public function login(LoginRequest $request): JsonResponse
    {
        $candidat = Candidat::where('email', $request->email)->first();

        if (!$candidat || !Hash::check($request->password, $candidat->password)) {
            return response()->json([
                'success' => false,
                'message' => 'Identifiants incorrects.',
            ], 401);
        }

        $candidat->tokens()->delete();
        $token = $candidat->createToken('auth_token')->plainTextToken;

        return response()->json([
            'success' => true,
            'message' => 'Connexion réussie.',
            'data'    => [
                'candidat'   => new CandidatResource($candidat),
                'token'      => $token,
                'token_type' => 'Bearer',
            ]
        ]);
    }

    public function logout(Request $request): JsonResponse
    {
        $request->user()->currentAccessToken()->delete();

        return response()->json([
            'success' => true,
            'message' => 'Déconnexion réussie.',
        ]);
    }
}
