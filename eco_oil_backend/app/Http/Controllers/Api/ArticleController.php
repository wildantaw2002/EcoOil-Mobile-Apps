<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Article;

class ArticleController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        return response()->json(Article::latest()->get());
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        // CRUD handled by Filament for Admin
    }

    /**
     * Display the specified resource.
     */
    public function show(string $id)
    {
        return response()->json(Article::findOrFail($id));
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, string $id)
    {
        // CRUD handled by Filament for Admin
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(string $id)
    {
        // CRUD handled by Filament for Admin
    }
}
