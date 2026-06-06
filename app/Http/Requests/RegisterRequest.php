<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class RegisterRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'nom' => 'required|string|max:255',
            'prenoms' => 'required|string|max:255',
            'date_naissance' => 'required|date|before:today',
            'telephone' => 'required|string|unique:candidats|regex:/^[0-9]{9,}$/',
            'email' => 'required|string|email|max:255|unique:candidats',
            'password' => 'required|string|min:8|confirmed',
        ];
    }

    public function messages(): array
    {
        return [
            'nom.required' => 'Le nom est requis',
            'prenoms.required' => 'Les prénoms sont requis',
            'date_naissance.required' => 'La date de naissance est requise',
            'date_naissance.before' => 'La date de naissance doit être dans le passé',
            'telephone.required' => 'Le téléphone est requis',
            'telephone.unique' => 'Ce numéro de téléphone est déjà utilisé',
            'telephone.regex' => 'Le numéro de téléphone doit contenir au moins 9 chiffres',
            'email.required' => 'L\'email est requis',
            'email.unique' => 'Cet email est déjà utilisé',
            'password.required' => 'Le mot de passe est requis',
            'password.min' => 'Le mot de passe doit contenir au moins 8 caractères',
            'password.confirmed' => 'La confirmation du mot de passe ne correspond pas',
        ];
    }
}
