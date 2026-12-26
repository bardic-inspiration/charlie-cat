extends RefCounted
## Key frames for a row of numbers: a packed pose, or one paw. Tangents never
## overshoot a key, so a hold stays a hold and a planted paw stays planted.
var times := PackedFloat32Array()
var rows: Array[PackedFloat32Array] = []
var slopes: Array[PackedFloat32Array] = []

func key(t: float, row: PackedFloat32Array) -> void:
    times.append(t)
    rows.append(row)
    slopes.clear()

func _tangents() -> void:
    var n := rows.size()
    for k in n:
        var m := PackedFloat32Array()
        m.resize(rows[k].size())
        if k>0 and k<n-1:
            var before := times[k]-times[k-1]
            var after := times[k+1]-times[k]
            for i in m.size():
                var a := (rows[k][i]-rows[k-1][i])/before
                var b := (rows[k+1][i]-rows[k][i])/after
                if a*b>0.:
                    var mean := (a*after+b*before)/(before+after)
                    m[i]=signf(mean)*minf(absf(mean),3.*minf(absf(a),absf(b)))
        slopes.append(m)

func at(t: float) -> PackedFloat32Array:
    if slopes.is_empty(): _tangents()
    var last := rows.size()-1
    if t<=times[0]: return rows[0]
    if t>=times[last]: return rows[last]
    var k := 1
    while times[k]<t: k+=1
    var h := times[k]-times[k-1]
    var u := (t-times[k-1])/h
    var v := u*u
    var w := v*u
    var a := 2.*w-3.*v+1.
    var b := (w-2.*v+u)*h
    var c := 3.*v-2.*w
    var d := (w-v)*h
    var from := rows[k-1]
    var to := rows[k]
    var out := slopes[k-1]
    var into := slopes[k]
    var row := PackedFloat32Array()
    row.resize(from.size())
    for i in row.size(): row[i]=a*from[i]+b*out[i]+c*to[i]+d*into[i]
    return row
