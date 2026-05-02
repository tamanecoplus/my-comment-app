@extends('layouts.app')

@section('title', 'コメント投稿')

@section('content')
<h1>コメント一覧</h1>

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

<ul style="list-style:none; padding:0;">
    @forelse ($comments as $comment)
        <li style="border:1px solid #ddd; border-radius:4px; padding:0.75rem; margin-bottom:0.5rem; display:flex; justify-content:space-between; align-items:flex-start; gap:1rem;">
            <div>
                <div style="white-space:pre-wrap; word-break:break-word;">{{ $comment->body }}</div>
                <div style="font-size:0.8rem; color:#666; margin-top:0.25rem;">{{ $comment->created_at->format('Y-m-d H:i') }}</div>
            </div>
            <form action="/post/{{ $comment->id }}" method="POST"
                  onsubmit="return confirm('削除しますか?');" style="flex-shrink:0;">
                @csrf
                @method('DELETE')
                <button type="submit" class="btn-danger">削除</button>
            </form>
        </li>
    @empty
        <li style="color:#666;">まだコメントはありません。</li>
    @endforelse
</ul>
@endsection
