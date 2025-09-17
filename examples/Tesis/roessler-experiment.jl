include("../../cycling-sigs/CyclingSignatures.jl/src/CyclingSignatures-include-file.jl")

using DynamicalSystems

function roessler(u0=[1.0, -2.0, 0.1]; a = 0.432, b = 2.0, c = 4.0)
  return CoupledODEs(roessler_rule, u0, [a, b, c])
end
@inbounds function roessler_rule(u, p, t)
  du1 = -u[2]-u[3]
  du2 = u[1] + p[1]*u[2]
  du3 = p[2] + u[3]*(u[1] - p[3])
  return SVector{3}(du1, du2, du3)
end

function roesslerTrajForCycling()
  ds = roessler()
  dt = 0.1
  sol,_ = trajectory(ds, 10000, Δt=0.01)

  Y_init = Matrix(sol[:,:])'[:,100:end]
  resample_boxsize = 1.0
  resample_sb_radius = 3.0
  roessler_f(v) = Vector(ds.integ.f(v, ds.integ.p, 0))
  
  Y_res, t_vec = resampleToConsistent(ds, Y_init, resample_boxsize, dt, sb_radius = resample_sb_radius, sb_fct=roessler_f)
  Z_res = mapslices(v->normalize(roessler_f(v),2 ), Y_res, dims=[1])
  return Y_res, Z_res, t_vec
end

Y_roessler, Z_roessler, t_roessler = roesslerTrajForCycling()

r=4
k=2
runAndSaveExperimentWithRK("roessler", Y_roessler, Z_roessler, r, k, t = t_roessler)


r=5
k=3
runAndSaveExperimentWithRK("roessler", Y_roessler, Z_roessler, r, k, t = t_roessler)



roesslerResults_4_2 = SubsegmentResultReduced.(load(dir_name*"roessler-results_4_2.jld2", "roesslerResults"));
roessler_r = 1
sig1_l,_ = subspaceFrequencyMatrix(roesslerResults_4_2, 1, roessler_r)
roesslerResults_5_3 = SubsegmentResultReduced.(load(dir_name*"roessler-results_4_1.jld2", "results"));
roessler_r = 0.5
sig1_l,_ = subspaceFrequencyMatrix(roesslerResults_4_1, 1, roessler_r)
