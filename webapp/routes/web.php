<?php

use App\Http\Controllers\AuthController;
use App\Http\Controllers\CommentController;
use App\Http\Controllers\UserController;
use Illuminate\Support\Facades\Route;

// コメント一覧（認証不要）
Route::get('/', [CommentController::class, 'index']);

// コメント投稿・削除（要ログイン）
Route::middleware('auth')->group(function () {
    Route::post('/post', [CommentController::class, 'store']);
    Route::delete('/post/{comment}', [CommentController::class, 'destroy']);
});

// ゲストのみ
Route::middleware('guest')->group(function () {
    Route::get('/register', [AuthController::class, 'registerForm']);
    Route::post('/register', [AuthController::class, 'register']);
    Route::get('/login', [AuthController::class, 'loginForm']);
    Route::post('/login', [AuthController::class, 'login']);
});

// 要ログイン
Route::middleware('auth')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/settings', [UserController::class, 'edit']);
    Route::put('/settings', [UserController::class, 'update']);
    Route::delete('/user', [UserController::class, 'destroy']);
});
