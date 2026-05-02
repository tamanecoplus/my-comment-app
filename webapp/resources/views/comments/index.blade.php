@extends('layouts.app')

@section('title', 'コメント投稿')

@section('content')
<h1>コメント一覧</h1>

@auth
    @if ($errors->any())
        <div class="error">
            @foreach ($errors->all() as $error)
                <div>{{ $error }}</div>
            @endforeach
        </div>
    @endif

    <form class="main-form" action="/post" method="POST">
        @csrf
        <textarea name="body" rows="3" placeholder="コメントを入力" required>{{ old('body') }}</textarea>
        <div>
            <button type="submit">投稿</button>
        </div>
    </form>
@else
    <p style="color:#666; font-size:0.9rem; margin-bottom:1.5rem;">
        コメントを投稿するには<a href="/login">ログイン</a>してください。
    </p>
@endauth

<ul style="list-style:none; padding:0;">
    @forelse ($comments as $comment)
        <li style="border:1px solid #ddd; border-radius:4px; padding:0.75rem; margin-bottom:0.5rem; display:flex; justify-content:space-between; align-items:flex-start; gap:1rem;">
            <div>
                <div style="font-size:0.8rem; color:#555; margin-bottom:0.25rem;">
                    {{ $comment->user?->name ?? '(退会済み)' }}
                </div>
                <div style="white-space:pre-wrap; word-break:break-word;">{{ $comment->body }}</div>
                <div style="font-size:0.8rem; color:#666; margin-top:0.25rem;">{{ $comment->created_at->format('Y-m-d H:i') }}</div>
            </div>
            @auth
                @if ($comment->user_id === Auth::id())
                    <form action="/post/{{ $comment->id }}" method="POST"
                          onsubmit="return confirm('削除しますか?');" style="flex-shrink:0;">
                        @csrf
                        @method('DELETE')
                        <button type="submit" class="btn-danger">削除</button>
                    </form>
                @endif
            @endauth
        </li>
    @empty
        <li style="color:#666;">まだコメントはありません。</li>
    @endforelse
</ul>
@endsection
