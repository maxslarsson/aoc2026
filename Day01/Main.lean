import Std.Data.HashMap

abbrev LocId := Nat

def sample : Array LocId :=
  #[57, 57, 55, 57, 76, 78, 57, 45, 43, 78, 43, 76, 43, 78, 57, 45, 57, 76, 43, 43, 76]

def increment (prev : Option Nat) : Option Nat :=
  some ((prev.getD 0) + 1)

theorem increment_none : increment none = some 1 := rfl
theorem increment_some (n : Nat) : increment (some n) = some (n + 1) := rfl

def tally (ids : Array LocId) : Array (LocId × Nat) :=
  let initial := Std.HashMap.emptyWithCapacity ids.size
  let m := ids.foldl (fun m id => m.alter id increment) initial
  m.toArray

def part1 (counts : Array (LocId × Nat)) (h : 3 <= counts.size) : Nat :=
  let sorted := counts.mergeSort (·.snd > ·.snd)
  have hs : sorted.size = counts.size := Array.size_mergeSort
  let a := sorted[0].fst
  let b := sorted[1].fst
  let c := sorted[2].fst
  a * b * c

#guard part1 (tally sample) (by native_decide) == 186276

def part2 (counts : Array (LocId × Nat)) (h : 3 <= counts.size) : Nat :=
  let sorted := counts.mergeSort (·.snd <= ·.snd)
  have hs : sorted.size = counts.size := Array.size_mergeSort
  let a := sorted[0].fst
  let b := sorted[1].fst
  let c := sorted[2].fst
  a * b * c

#guard part2 (tally sample) (by native_decide) == 193050

def main (args : List String) : IO Unit := do
  let lines ← IO.FS.lines (args.headD "inputs/day01.txt")
  let ids : Array LocId := lines.map String.toNat!
  let counts := tally ids
  if h : 3 <= counts.size then
    let res := part1 counts h
    IO.println s!"Part 1: {res}"
    let res := part2 counts h
    IO.println s!"Part 2: {res}"
  else
    throw (IO.userError "need at least three distinct IDs")
