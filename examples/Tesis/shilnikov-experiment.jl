using DynamicalSystems
using JLD2

# define ODE
function shilnikov(u0=[-0.23;-0.29;0.07]; a = 0.4, b = 0.58)
  return CoupledODEs(shilnikov_rule, u0, [a, b])
end
@inbounds function shilnikov_rule(u, p, t)
  du = zeros(3, 1)
  du1 = u[2]
  du2 = u[3]
  du3 = -p[1]*u[3] - u[2] + p[2]*u[1]*(1-u[1]^2)
  return SVector{3}(du1, du2, du3)
end

function shilnikovTrajForCycling()
  ds = shilnikov()
  dt = 0.1
  sol,_ = trajectory(ds, 10000, Δt=1e-2)

  Y_init = Matrix(sol[:,:])'[:,100:end]
  resample_boxsize = 1.0
  resample_sb_radius = 3.0
  shilnikov_f(v) = Vector(ds.integ.f(v, ds.integ.p, 0))
  
  Y_res, t_vec = resampleToConsistent(ds, Y_init, resample_boxsize, dt, sb_radius = resample_sb_radius, sb_fct=shilnikov_f)
  Z_res = mapslices(v->normalize(shilnikov_f(v),2 ), Y_res, dims=[1])
  return Y_res, Z_res, t_vec
end

Y_shilnikov, Z_shilnikov, t_shilnikov = shilnikovTrajForCycling()

# r = 10, k = 9
runAndSaveExperimentWithRK("shilnikov", Y_shilnikov, Z_shilnikov, 10, 9, t = t_shilnikov)
shilnikovResults_10_9 = SubsegmentResultReduced.(load(dir_name*"shilnikov-results_10_9.jld2", "results"));

# r = 15, k = 9
runAndSaveExperimentWithRK("shilnikov", Y_shilnikov, Z_shilnikov, 15, 9, t = t_shilnikov)
shilnikovResults_15_9 = SubsegmentResultReduced.(load(dir_name*"shilnikov-results_15_9.jld2", "results"));

# r = 15, k = 10
runAndSaveExperimentWithRK("shilnikov", Y_shilnikov, Z_shilnikov, 15, 10, t = t_shilnikov)
shilnikovResults_15_10 = SubsegmentResultReduced.(load(dir_name*"shilnikov-results_15_10.jld2", "results"));


###
boxsize_shilnikov = 15
sb_radius_shilnikov = 9
# comparison space con betti = 1
ts_shilnikov_1 = trajectoryToTrajectorySpaceSB(Y_shilnikov, Z_shilnikov, boxsize_shilnikov, sb_radius_shilnikov, t_vec = t_shilnikov; filter_missing=true, shortest_path_fix=true)

boxsize_shilnikov = 15
sb_radius_shilnikov = 10
# comparison space con betti = 7
ts_shilnikov_2 = trajectoryToTrajectorySpaceSB(Y_shilnikov, Z_shilnikov, boxsize_shilnikov, sb_radius_shilnikov, t_vec = t_shilnikov; filter_missing=true, shortest_path_fix=true)

boxsize_shilnikov = 8
sb_radius_shilnikov = 3
ts_shilnikov_3 = trajectoryToTrajectorySpaceSB(Y_shilnikov, Z_shilnikov, boxsize_shilnikov, sb_radius_shilnikov, t_vec = t_shilnikov; filter_missing=true, shortest_path_fix=true)

n = 1000
shilnikovExperimentParams = map(i->SubsegmentSampleParameter(i,n), 10:10:1000)

shilnikovExperiments = map(shilnikovExperimentParams) do p
    RandomSubsegmentExperiment(ts_shilnikov, p, boxsize_shilnikov)
end

times, shilnikovResults = runExperimentsWithTimer(shilnikovExperiments)

dir_name = "examples/CustomExperiments/"
jldsave(dir_name*"shilnikov-results.jld2", shilnikovResults=shilnikovResults, times=times)
shilnikovResults = SubsegmentResultReduced.(load(dir_name*"shilnikov-results.jld2", "shilnikovResults"));