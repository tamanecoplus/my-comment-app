<?php

namespace App\Http\Controllers;

use App\Models\Comment;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Storage;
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
            'body'  => ['required', 'string', 'max:1000'],
            'image' => ['nullable', 'image', 'mimes:jpeg,png,gif,webp', 'max:5120'],
        ]);

        $imagePath = null;
        if ($request->hasFile('image')) {
            $imagePath = $request->file('image')->store('comments');
        }

        Comment::create([
            'body'       => $validated['body'],
            'user_id'    => Auth::id(),
            'image_path' => $imagePath,
        ]);

        return redirect('/');
    }

    public function destroy(Comment $comment): RedirectResponse
    {
        abort_unless($comment->user_id === Auth::id(), 403);

        if ($comment->image_path) {
            Storage::delete($comment->image_path);
        }

        $comment->delete();

        return redirect('/');
    }
}
