<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;

class PengepulVerificationController extends Controller
{
    /**
     * Daftar semua pengepul (filter by status)
     */
    public function index(Request $request)
    {
        $status = $request->query('status', 'pending'); // pending | active | rejected | all

        $query = User::where('role', 'pengepul');

        if ($status !== 'all') {
            $query->where('status', $status);
        }

        $pengepuls = $query->orderBy('created_at', 'desc')->get();

        return response()->json($pengepuls);
    }

    /**
     * Setujui pengepul
     */
    public function approve($id)
    {
        $user = User::where('id', $id)->where('role', 'pengepul')->firstOrFail();

        $user->update(['status' => 'active']);

        // Kirim notifikasi ke pengepul bahwa akun disetujui
        \App\Models\Notification::create([
            'user_id' => $user->id,
            'title'   => 'Akun Diverifikasi ✅',
            'message' => 'Selamat! Akun Pengepul Anda telah diverifikasi oleh admin. Anda sekarang dapat masuk dan mulai menerima permintaan pickup.',
            'type'    => 'verification',
        ]);

        return response()->json([
            'message' => 'Akun pengepul berhasil diverifikasi.',
            'user'    => $user,
        ]);
    }

    /**
     * Tolak pengepul
     */
    public function reject($id)
    {
        $user = User::where('id', $id)->where('role', 'pengepul')->firstOrFail();

        $user->update(['status' => 'rejected']);

        // Kirim notifikasi ke pengepul bahwa akun ditolak
        \App\Models\Notification::create([
            'user_id' => $user->id,
            'title'   => 'Pendaftaran Ditolak ❌',
            'message' => 'Maaf, pendaftaran akun Pengepul Anda telah ditolak oleh admin. Silakan hubungi admin untuk informasi lebih lanjut.',
            'type'    => 'verification',
        ]);

        return response()->json([
            'message' => 'Akun pengepul telah ditolak.',
            'user'    => $user,
        ]);
    }
}
