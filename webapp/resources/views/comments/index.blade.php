<!DOCTYPE html>
<html lang="ja">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>コメント投稿</title>
    <style>
        body { font-family: system-ui, sans-serif; max-width: 640px; margin: 2rem auto; padding: 0 1rem; }
        h1 { font-size: 1.5rem; }
        form.post-form { display: flex; flex-direction: column; gap: 0.5rem; margin-bottom: 2rem; }
        textarea { width: 100%; padding: 0.5rem; font-size: 1rem; box-sizing: border-box; }
        button { padding: 0.5rem 1rem; cursor: pointer; }
        .error { color: #c00; margin-bottom: 1rem; }
        ul.comments { list-style: none; padding: 0; }
        ul.comments li { border: 1px solid #ddd; border-radius: 4px; padding: 0.75rem; margin-bottom: 0.5rem; display: flex; justify-content: space-between; align-items: flex-start; gap: 1rem; }
        .body { white-space: pre-wrap; word-break: break-word; flex: 1; }
        .meta { font-size: 0.8rem; color: #666; margin-top: 0.25rem; }
        .delete-btn { background: transparent; border: 1px solid #c00; color: #c00; border-radius: 4px; }
    </style>
</head>
<body>
    <h1>コメント投稿</h1>

    @if ($errors->any())
        <div class="error">
            @foreach ($errors->all() as $error)
                <div>{{ $error }}</div>
            @endforeach
        </div>
    @endif

    <form class="post-form" action="/post" method="POST">
        @csrf
        <textarea name="body" rows="3" placeholder="コメントを入力" required>{{ old('body') }}</textarea>
        <div>
            <button type="submit">投稿</button>
        </div>
    </form>

    <ul class="comments">
        @forelse ($comments as $comment)
            <li>
                <div>
                    <div class="body">{{ $comment->body }}</div>
                    <div class="meta">{{ $comment->created_at->format('Y-m-d H:i') }}</div>
                </div>
                <form action="/post/{{ $comment->id }}" method="POST" onsubmit="return confirm('削除しますか?');">
                    @csrf
                    @method('DELETE')
                    <button type="submit" class="delete-btn">削除</button>
                </form>
            </li>
        @empty
            <li>まだコメントはありません。</li>
        @endforelse
    </ul>
</body>
</html>
