<?php

namespace App\Http\Controllers;

use App\Models\Comment;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\View\View;

class CommentController extends Controller
{
    public function index(): View
    {
        $comments = Comment::with('user')->orderBy('created_at', 'desc')->get();

        return view('comments.index', ['comments' => $comments]);
    }

    public function store(Request $request): RedirectResponse
    {
        $validated = $request->validate([
            'body' => ['required', 'string', 'max:1000'],
        ]);

        $validated['user_id'] = Auth::id();

        Comment::create($validated);

        return redirect('/');
    }

    public function destroy(Comment $comment): RedirectResponse
    {
        abort_unless($comment->user_id === Auth::id(), 403);

        $comment->delete();

        return redirect('/');
    }
}
