@extends('layouts.app')

@section('title', 'ログイン')

@section('content')
<h1>ログイン</h1>

@if ($errors->any())
    <div class="error">
        @foreach ($errors->all() as $error)
            <div>{{ $error }}</div>
        @endforeach
    </div>
@endif

<form class="main-form" action="/login" method="POST">
    @csrf
    <label>メールアドレス</label>
    <input type="email" name="email" value="{{ old('email') }}" required autofocus>

    <label>パスワード</label>
    <input type="password" name="password" required>

    <label style="flex-direction:row; display:flex; align-items:center; gap:0.4rem;">
        <input type="checkbox" name="remember"> ログイン状態を保持する
    </label>

    <div>
        <button type="submit">ログイン</button>
    </div>
</form>

<a class="link" href="/register">アカウントをお持ちでない方はこちら</a>
@endsection
