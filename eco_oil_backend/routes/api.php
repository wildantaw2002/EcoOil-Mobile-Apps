<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\PickupController;
use App\Http\Controllers\Api\NotificationController;
use App\Http\Controllers\Api\PengepulVerificationController;

Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);

Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/user', [AuthController::class, 'profile']);

    Route::apiResource('pickups', PickupController::class);

    Route::get('/notifications', [NotificationController::class, 'index']);
    Route::put('/notifications/{id}/read', [NotificationController::class, 'markAsRead']);

    Route::get('/articles', [\App\Http\Controllers\Api\ArticleController::class, 'index']);
    Route::get('/articles/{id}', [\App\Http\Controllers\Api\ArticleController::class, 'show']);

    // Admin: Verifikasi Pengepul
    Route::get('/admin/pengepul', [PengepulVerificationController::class, 'index']);
    Route::post('/admin/pengepul/{id}/approve', [PengepulVerificationController::class, 'approve']);
    Route::post('/admin/pengepul/{id}/reject', [PengepulVerificationController::class, 'reject']);
});

