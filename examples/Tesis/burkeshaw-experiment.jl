include("../../cycling-sigs/CyclingSignatures.jl/src/CyclingSignatures-include-file.jl")

using DynamicalSystems
using JLD2

function burke_shaw(u0=[1, -2, 0.1]; a = 10.0, b = 4.271, c = 0.0)
  return CoupledODEs(burke_shaw_rule, u0, [a, b])
end
@inbounds function burke_shaw_rule(u, p, t)
  du1 = -p[1] * (u[1] + u[2])
  du2 = -u[2] - p[1] * u[1] * u[3]
  du3 = p[2] + p[1] * u[1] * u[2]
  return SVector{3}(du1, du2, du3)
end

function burkeShawTrajForCycling()
  ds = burke_shaw()
  dt = 0.1
  sol,_ = trajectory(ds, 10000, Δt=0.01)

  Y_init = Matrix(sol[:,:])'[:,100:end]
  resample_boxsize = 1.0
  resample_sb_radius = 3.0
  burkeshaw_f(v) = Vector(ds.integ.f(v, ds.integ.p, 0))
  
  Y_res, t_vec = resampleToConsistent(ds, Y_init, resample_boxsize, dt, sb_radius = resample_sb_radius, sb_fct=burkeshaw_f)
  Z_res = mapslices(v->normalize(burkeshaw_f(v),2 ), Y_res, dims=[1])
  return Y_res, Z_res, t_vec
end

Y_burkeshaw, Z_burkeshaw, t_burkeshaw = burkeShawTrajForCycling()

name = "burkeshaw"
r=8
k=3
runAndSaveExperimentWithRK("burkeshaw", Y_burkeshaw, Z_burkeshaw, r, k, t = t_burkeshaw)

ts_burkeshaw_8_3 = trajectoryToTrajectorySpaceSB(Y_burkeshaw,Z_burkeshaw, r, k, filter_missing=true,shortest_path_fix=true)
saveTrajectorySpace("burkeshaw_8_3", ts_burkeshaw_8_3)

burkeshawResults_8_3 = SubsegmentResultReduced.(load(dir_name*"burkeshaw-results_8_3.jld2", "results"));
burkeshaw_r = 6
sig1_l,_ = subspaceFrequencyMatrix(burkeshawResults_8_3, 1, burkeshaw_r)

r=5
k=3
ts_burkeshaw_5_3 = trajectoryToTrajectorySpaceSB(Y_burkeshaw,Z_burkeshaw, r, k, filter_missing=true,shortest_path_fix=true)
saveTrajectorySpace("burkeshaw_5_3", ts_burkeshaw_5_3)

runAndSaveExperimentWithRK("burkeshaw", Y_burkeshaw, Z_burkeshaw, r, k, t = t_burkeshaw)
burkeshawResults_5_3 = SubsegmentResultReduced.(load(dir_name*"burkeshaw-results_5_3.jld2", "results"));
burkeshaw_r = 4
sig1_l,_ = subspaceFrequencyMatrix(burkeshawResults_5_3, 1, burkeshaw_r)
