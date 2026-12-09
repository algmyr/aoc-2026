backtrack_once =: {{
  ix =. y - x
  nn =. <.-: <: <.@%: >: 8 * ix
  tri =. -: nn * >: nn
  offset =. ix - tri
  (2*nn) - offset
}}

backtrack =: backtrack_once ^: (<:) ^: _ "0

data =: 1!:1 [ 3
'seed start length' =: {:@cut &> cutLF data
start =: ". start
length =: ". length

echo seed {~ (#seed) backtrack start + <: i. length
start =: start + 10x^14
echo seed {~ (#seed) backtrack start + <: i. length

exit 0
