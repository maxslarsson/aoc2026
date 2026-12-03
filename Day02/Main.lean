inductive State where
  | r
  | o
  | y
  | g
  | b
  | v
deriving Repr, DecidableEq

def State.ofChar? : Char → Option State
  | 'r' => some .r
  | 'o' => some .o
  | 'y' => some .y
  | 'g' => some .g
  | 'b' => some .b
  | 'v' => some .v
  | _   => none

def State.start : State := .r
def State.len : Nat := 6

def State.distanceToWaypoint (cur w : State) : Nat :=
  (w.ctorIdx + State.len - cur.ctorIdx - 1) % State.len + 1

theorem State.ctorIdx_lt (s : State) : s.ctorIdx < State.len := by
  cases s <;> decide

theorem State.distance_self (s : State) : s.distanceToWaypoint s = State.len := by
  cases s <;> rfl

theorem State.distance_bounds (s1 s2 : State) :
  let d := s1.distanceToWaypoint s2
  1 ≤ d ∧ d ≤ State.len := by
  cases s1 <;> cases s2 <;> decide

theorem State.distance_lands (s1 s2 : State) :
  (s1.ctorIdx + (s1.distanceToWaypoint s2)) % State.len = s2.ctorIdx := by
  cases s1 <;> cases s2 <;> rfl

-- Examples from the `obbvb` program
#guard State.r.distanceToWaypoint State.o == 1
#guard State.o.distanceToWaypoint State.b == 3
#guard State.b.distanceToWaypoint State.b == 6
#guard State.b.distanceToWaypoint State.v == 1
#guard State.v.distanceToWaypoint State.b == 5

def parse (program : String) : List State :=
  program.toList.filterMap State.ofChar?

/-- Total distance after visiting `waypoints`, starting at `s` having already gone `d`. -/
def walk (s : State) (total : Nat) : List State → Nat
  | [] => total
  | e :: rest => walk e (total + s.distanceToWaypoint e) rest

theorem walk_bounds (s : State) (total : Nat) (ws : List State) :
  let d := walk s total ws
  total + ws.length ≤ d ∧ d ≤ total + ws.length * State.len := by
  induction ws generalizing s total with
  | nil => simp [walk]
  | cons e rest ih =>
    have tail := ih e (total + s.distanceToWaypoint e)
    have step := State.distance_bounds s e
    simp only [walk, State.len, List.length_cons] at *
    omega

theorem walk_lands (s : State) (total : Nat) (ws : List State) :
  (s.ctorIdx + walk s total ws) % State.len = (total + (ws.getLastD s).ctorIdx) % State.len := by
  induction ws generalizing s total with
  | nil => simp only [walk, Nat.add_comm, List.getLastD_nil]
  | cons e rest ih =>
    have tail := ih e (total + s.distanceToWaypoint e)
    have step := State.distance_lands s e
    simp only [walk, State.len, List.getLastD_cons] at *
    omega

def part1 (waypoints : List State) : Nat :=
  walk State.start 0 waypoints

theorem part1_bounds (ws : List State) :
  let total := part1 ws
  ws.length ≤ total ∧ total ≤ ws.length * State.len := by
  simp only [part1]
  have h := walk_bounds State.start 0 ws
  simp only [Nat.zero_add] at h
  exact h

theorem part1_lands (ws : List State) :
  part1 ws % State.len = (ws.getLastD State.start).ctorIdx := by
  simp only [part1]
  have h := walk_lands State.start 0 ws
  have b : State.start.ctorIdx = 0 := rfl
  have lt := (ws.getLastD State.start).ctorIdx_lt
  simp only [b, Nat.zero_add, lt, Nat.mod_eq_of_lt] at h
  exact h

#guard part1 (parse "obbvb") == 16
#guard part1 (parse "roygbv") == 11
#guard part1 (parse "vbgyor") == 30
#guard part1 (parse "vvvvvv") == 35

def reorder (waypoints : List State) : List State :=
  waypoints.mergeSort (State.start.distanceToWaypoint · ≥ State.start.distanceToWaypoint ·)

theorem reorder_perm (ws : List State) : List.Perm (reorder ws) ws := List.mergeSort_perm _ _
theorem reorder_length (ws : List State) : (reorder ws).length = ws.length := (reorder_perm ws).length_eq

#guard reorder (parse "vrvbvg") == parse "rvvvbg"

def part2 (waypoints : List State) : Nat :=
  part1 (reorder waypoints)

#guard part2 (parse "vrvbvg") == 33
#guard part2 (parse "groovyyoyo") == 55
#guard part2 (parse "roygbvroygbvroygbv") == 103

theorem part2_bounds (ws : List State) :
  let total := part2 ws
  ws.length ≤ total ∧ total ≤ ws.length * State.len := by
  simp only [part2]
  have h := part1_bounds (reorder ws)
  simp only [reorder_length] at h
  exact h

theorem part2_lands (ws : List State) :
  part2 ws % State.len = ((reorder ws).getLastD State.start).ctorIdx := by
  simp only [part2]
  have h := part1_lands (reorder ws)
  exact h

def main (args : List String) : IO Unit := do
  let program ← IO.FS.readFile (args.headD "inputs/day02.txt")
  let waypoints := parse program
  IO.println s!"Part 1: {part1 waypoints}"
  IO.println s!"Part 2: {part2 waypoints}"
