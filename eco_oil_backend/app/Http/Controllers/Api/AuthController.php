<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;

use App\Models\User;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

class AuthController extends Controller
{
    public function register(Request $request)
    {
        $request->validate([
            'name'     => 'required|string|max:255',
            'email'    => 'required|string|email|max:255|unique:users',
            'password' => 'required|string|min:8',
            'role'     => 'nullable|string|in:user,pengepul',
        ]);

        $role = $request->role ?? 'user';

        // Pengepul harus menunggu verifikasi admin terlebih dahulu
        $status = ($role === 'pengepul') ? 'pending' : 'active';

        $user = User::create([
            'name'     => $request->name,
            'email'    => $request->email,
            'password' => Hash::make($request->password),
            'role'     => $role,
            'status'   => $status,
        ]);

        // Jika pengepul pending, kembalikan info saja tanpa token
        if ($status === 'pending') {
            return response()->json([
                'status'  => 'pending',
                'message' => 'Pendaftaran berhasil! Akun Anda sedang menunggu verifikasi admin. Anda akan diberitahu setelah akun diverifikasi.',
                'user'    => $user,
            ], 201);
        }

        $token = $user->createToken('auth_token')->plainTextToken;

        return response()->json([
            'status'       => 'active',
            'access_token' => $token,
            'token_type'   => 'Bearer',
            'user'         => $user,
        ], 201);
    }

    public function login(Request $request)
    {
        $request->validate([
            'email'    => 'required|email',
            'password' => 'required',
        ]);

        $user = User::where('email', $request->email)->first();

        if (! $user || ! Hash::check($request->password, $user->password)) {
            throw ValidationException::withMessages([
                'email' => ['Kredensial yang diberikan tidak cocok dengan data kami.'],
            ]);
        }

        // Cek status akun
        if ($user->status === 'pending') {
            return response()->json([
                'status'  => 'pending',
                'message' => 'Akun Anda masih menunggu verifikasi dari admin. Silakan coba lagi setelah mendapat konfirmasi.',
            ], 403);
        }

        if ($user->status === 'rejected') {
            return response()->json([
                'status'  => 'rejected',
                'message' => 'Pendaftaran akun Anda sebagai Pengepul telah ditolak oleh admin. Silakan hubungi admin untuk informasi lebih lanjut.',
            ], 403);
        }

        $token = $user->createToken('auth_token')->plainTextToken;

        return response()->json([
            'status'       => 'active',
            'access_token' => $token,
            'token_type'   => 'Bearer',
            'user'         => $user,
        ]);
    }

    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()->delete();

        return response()->json([
            'message' => 'Logged out successfully'
        ]);
    }

    public function profile(Request $request)
    {
        return response()->json($request->user());
    }
}
