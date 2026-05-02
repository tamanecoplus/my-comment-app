<!DOCTYPE html>
<html lang="ja">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>@yield('title', 'コメント投稿アプリ')</title>
    <style>
        * { box-sizing: border-box; }
        body { font-family: system-ui, sans-serif; max-width: 640px; margin: 2rem auto; padding: 0 1rem; }
        nav { display: flex; justify-content: space-between; align-items: center; margin-bottom: 1.5rem; padding-bottom: 0.75rem; border-bottom: 1px solid #ddd; }
        nav .brand { font-weight: bold; text-decoration: none; color: inherit; }
        nav .nav-links { display: flex; gap: 1rem; align-items: center; font-size: 0.9rem; }
        nav .nav-links a { color: #444; text-decoration: none; }
        nav .nav-links a:hover { text-decoration: underline; }
        h1 { font-size: 1.5rem; margin-top: 0; }
        .error { color: #c00; margin-bottom: 1rem; }
        .success { color: #080; margin-bottom: 1rem; }
        form.main-form { display: flex; flex-direction: column; gap: 0.5rem; margin-bottom: 2rem; }
        label { font-size: 0.9rem; color: #333; }
        input[type=text], input[type=email], input[type=password], textarea {
            width: 100%; padding: 0.5rem; font-size: 1rem; border: 1px solid #ccc; border-radius: 4px;
        }
        button[type=submit] { padding: 0.5rem 1.25rem; cursor: pointer; }
        .btn-danger { background: transparent; border: 1px solid #c00; color: #c00; border-radius: 4px; padding: 0.4rem 0.75rem; cursor: pointer; }
        .link { color: #444; font-size: 0.9rem; }
    </style>
</head>
<body>
    <nav>
        <a class="brand" href="/">コメント投稿アプリ</a>
        <div class="nav-links">
            @auth
                <span>{{ Auth::user()->name }}</span>
                <a href="/settings">設定</a>
                <form action="/logout" method="POST" style="margin:0">
                    @csrf
                    <button type="submit" style="background:none;border:none;padding:0;cursor:pointer;color:#444;font-size:0.9rem;">
                        ログアウト
                    </button>
                </form>
            @else
                <a href="/login">ログイン</a>
                <a href="/register">新規登録</a>
            @endauth
        </div>
    </nav>

    @yield('content')
</body>
</html>
