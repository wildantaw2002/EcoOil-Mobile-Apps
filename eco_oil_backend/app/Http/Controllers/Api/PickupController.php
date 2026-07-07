<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Pickup;

class PickupController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index(Request $request)
    {
        $user = $request->user();

        if ($user->role === 'pengepul') {
            // Pengepul sees pickups assigned to them or unassigned
            $pickups = Pickup::where('pengepul_id', $user->id)
                ->orWhereNull('pengepul_id')
                ->get();
        } elseif ($user->role === 'admin') {
            $pickups = Pickup::all();
        } else {
            // User sees their own pickups
            $pickups = $user->pickups;
        }

        return response()->json($pickups);
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        $request->validate([
            'volume_liters' => 'required|numeric|min:0.1',
            'address' => 'required|string',
            'pickup_date' => 'required|date',
            'notes' => 'nullable|string',
        ]);

        $pickup = $request->user()->pickups()->create([
            'volume_liters' => $request->volume_liters,
            'address' => $request->address,
            'pickup_date' => $request->pickup_date,
            'notes' => $request->notes,
            'status' => 'pending',
        ]);

        return response()->json([
            'message' => 'Pickup requested successfully',
            'pickup' => $pickup
        ], 201);
    }

    /**
     * Display the specified resource.
     */
    public function show(string $id)
    {
        $pickup = Pickup::findOrFail($id);
        return response()->json($pickup);
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, string $id)
    {
        $pickup = Pickup::findOrFail($id);
        
        $request->validate([
            'status' => 'sometimes|in:pending,accepted,rejected,completed',
        ]);

        $oldStatus = $pickup->status;

        // If Pengepul accepts the pickup
        if ($request->status === 'accepted' && $request->user()->role === 'pengepul') {
            $pickup->pengepul_id = $request->user()->id;
        }

        $pickup->update($request->only('status', 'volume_liters', 'notes'));

        // Notification and Points Logic
        if ($request->status && $request->status !== $oldStatus) {
            if ($request->status === 'accepted') {
                \App\Models\Notification::create([
                    'user_id' => $pickup->user_id,
                    'title' => 'Pick-up Diterima',
                    'message' => 'Permintaan pick-up Anda (REQ-' . $pickup->id . ') telah diterima oleh pengepul dan akan segera dijemput.',
                    'type' => 'pickup'
                ]);
            } elseif ($request->status === 'completed') {
                // Calculate Points: 1 Liter = 20 Poin
                $pointsEarned = (int) ($pickup->volume_liters * 20);
                
                $user = $pickup->user;
                $user->points += $pointsEarned;
                $user->save();

                \App\Models\Notification::create([
                    'user_id' => $pickup->user_id,
                    'title' => 'Pick-up Selesai!',
                    'message' => 'Pick-up (REQ-' . $pickup->id . ') selesai. Anda mendapatkan tambahan ' . $pointsEarned . ' poin!',
                    'type' => 'points'
                ]);
            }
        }

        return response()->json([
            'message' => 'Pickup updated successfully',
            'pickup' => $pickup
        ]);
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(string $id)
    {
        $pickup = Pickup::findOrFail($id);
        $pickup->delete();

        return response()->json(['message' => 'Pickup deleted successfully']);
    }
}
