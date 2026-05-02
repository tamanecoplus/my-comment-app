@extends('layouts.app')

@section('title', 'ユーザー設定')

@section('content')
<h1>ユーザー設定</h1>

@if (session('success'))
    <div class="success">{{ session('success') }}</div>
@endif

@if ($errors->any())
    <div class="error">
        @foreach ($errors->all() as $error)
            <div>{{ $error }}</div>
        @endforeach
    </div>
@endif

{{-- プロフィール・パスワード更新 --}}
<form class="main-form" action="/settings" method="POST">
    @csrf
    @method('PUT')

    <label>名前</label>
    <input type="text" name="name" value="{{ old('name', Auth::user()->name) }}" required>

    <label>メールアドレス</label>
    <input type="email" name="email" value="{{ old('email', Auth::user()->email) }}" required>

    <hr style="border:none; border-top:1px solid #ddd; margin:0.5rem 0;">
    <p style="font-size:0.85rem; color:#666; margin:0;">パスワードを変更する場合のみ入力してください</p>

    <label>現在のパスワード</label>
    <input type="password" name="current_password">

    <label>新しいパスワード（8文字以上）</label>
    <input type="password" name="new_password">

    <label>新しいパスワード（確認）</label>
    <input type="password" name="new_password_confirmation">

    <div>
        <button type="submit">更新</button>
    </div>
</form>

{{-- 退会 --}}
<hr style="border:none; border-top:1px solid #ddd; margin:1.5rem 0;">
<h2 style="font-size:1.1rem; color:#c00;">退会</h2>
<p style="font-size:0.9rem; color:#666;">退会するとアカウントが削除されます。この操作は取り消せません。</p>

<form class="main-form" action="/user" method="POST"
      onsubmit="return confirm('本当に退会しますか？この操作は取り消せません。');">
    @csrf
    @method('DELETE')

    <label>パスワード（確認）</label>
    <input type="password" name="password" required>

    <div>
        <button type="submit" class="btn-danger">退会する</button>
    </div>
</form>
@endsection
