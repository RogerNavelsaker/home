# Resolve a ROOT flake input name to the lock node it points at, then emit "<node>\t<lastModified>".
# Input: flake.lock JSON, arg $n = input name as declared by the root flake (e.g. "nixpkgs").
# Root inputs map to a node name (string) or a follows path (array, absolute from root).
# Prints "-\t-" when the root has no such input. Lock node names are not input names (nixpkgs_2 can be the root's nixpkgs).
def walk($path; $node):
  if ($path | length) == 0 then $node
  else
    $path[0] as $p
    | (.nodes[$node].inputs[$p]) as $v
    | if $v == null then null
      elif ($v | type) == "string" then walk($path[1:]; $v)
      else walk($v + $path[1:]; .root)
      end
  end;

walk([$n]; .root) as $node
| if $node == null then "-\t-"
  else "\($node)\t\(.nodes[$node].locked.lastModified // "-")"
  end
