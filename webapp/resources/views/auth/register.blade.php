@extends('layouts.app')

@section('title', '新規登録')

@section('content')
<h1>新規登録</h1>

@if ($errors->any())
    <div class="error">
        @foreach ($errors->all() as $error)
            <div>{{ $error }}</div>
        @endforeach
    </div>
@endif

<form class="main-form" action="/register" method="POST">
    @csrf
    <label>名前</label>
    <input type="text" name="name" value="{{ old('name') }}" required autofocus>

    <label>メールアドレス</label>
    <input type="email" name="email" value="{{ old('email') }}" required>

    <label>パスワード（8文字以上）</label>
    <input type="password" name="password" required>

    <label>パスワード（確認）</label>
    <input type="password" name="password_confirmation" required>

    <div>
        <button type="submit">登録</button>
    </div>
</form>

<a class="link" href="/login">すでにアカウントをお持ちの方はこちら</a>
@endsection
