function runAndSaveExperimentWithRK(name, Y, Z, r, k; t = nothing)
  trajectorySpace = trajectoryToTrajectorySpaceSB(Y, Z, r, k, t_vec = t; filter_missing=true, shortest_path_fix=true)
  saveTrajectorySpace("$(name)_$(r)_$(k)", trajectorySpace)
  
  betti = getBetti(trajectorySpace)
  if (betti == 0)
    throw(ErrorException("betti number should be greater than 0"))
  end
  
  n = 1000
  experimentParams = map(i->SubsegmentSampleParameter(i,n), 10:10:1000)
  
  experiments = map(experimentParams) do p
    RandomSubsegmentExperiment(trajectorySpace, p, r)
  end
  
  times, results = runExperimentsWithTimer(experiments)
  dir_name = "examples/Tesis/"
  jldsave(dir_name * "$(name)-results_$(r)_$(k).jld2", results=results, times=times)
end

function saveTrajectorySpace(name::String, ts)
    dir = "examples/Tesis/TrajectorySpaces/"
    filename = dir * "$(name).jld2"
    @save filename ts
end

function loadTrajectorySpace(name::String)
    dir = "examples/Tesis/TrajectorySpaces/"
    filename = dir * "$(name).jld2"
    @load filename ts
    return ts
end