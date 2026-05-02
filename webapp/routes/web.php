<?php

use App\Http\Controllers\CommentController;
use Illuminate\Support\Facades\Route;

Route::get('/', [CommentController::class, 'index']);
Route::post('/post', [CommentController::class, 'store']);
Route::delete('/post/{comment}', [CommentController::class, 'destroy']);
