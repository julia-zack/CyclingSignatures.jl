function getTrajectorySpaceVectorField(trajectorySpace::TrajectorySpace)
  return getTrajectory(trajectorySpace).trajectory
end

function getTrajectorySpaceTrajectoryPoints(trajectorySpace::TrajectorySpace)
  trajectorySpaceVectorField = getTrajectorySpaceVectorField(trajectorySpace)
  dim = getDimension(trajectorySpace)
  
  return trajectorySpaceVectorField[1:dim, :]
end

function getTrajectorySpaceTrajectoryVectors(trajectorySpace::TrajectorySpace)
  trajectorySpaceVectorField = getTrajectorySpaceVectorField(trajectorySpace)
  dim = getDimension(trajectorySpace)
  
  return trajectorySpaceVectorField[dim+1:dim*2, :]
end

function getDimension(trajectorySpace::TrajectorySpace)
  trajectorySpaceVectorField = getTrajectorySpaceVectorField(trajectorySpace)
  
  dim = size(trajectorySpaceVectorField, 1)
  if (mod(dim, 3) == 0)
    return 3
  end
  return 2
end

function getTrajectorySpaceSize(trajectorySpace::TrajectorySpace)
  trajectorySpaceVectorField = getTrajectorySpaceVectorField(trajectorySpace)
  return size(trajectorySpaceVectorField, 2)
end

function getSphereBundleTangentField(trajectorySpace::TrajectorySpace)
  trajectoryPoints = getTrajectorySpaceTrajectoryPoints(trajectorySpace)
  trajectoryVectors = getTrajectorySpaceTrajectoryVectors(trajectorySpace)
  
  boxSpace = getBoxSpace(trajectorySpace)
  boxSize = boxSpace.boxsize
  sb_radius = boxSpace.sphereBundleRadius
  
  SB_pts = unique([quantize(trajectoryPoints, boxSize);quantizeSB(trajectoryVectors, sb_radius)],dims=2)
  return SB_pts
end

function getDistanceMatrix(trajectorySpace::TrajectorySpace)
  SB_pts = getSphereBundleTangentField(trajectorySpace)
  return sphereBundleDistanceMatrix(SB_pts)
end

function getComplex(trajectorySpace::TrajectorySpace)
  dm_pts = getDistanceMatrix(trajectorySpace)
  cplx, h1_gen, h1 = boxSpaceH1Info(dm_pts)
  return cplx
end

function getBetti(trajectorySpace::TrajectorySpace)
  boxSpace = getBoxSpace(trajectorySpace)
  return betti_1(boxSpace.h1)
end

function getSigsWithEnoughAppearences(results::Vector, rthickening::Real)
  cms = subspaceDistribution.(results, 1, rthickening)
  allkeys = union(keys.(cms)...)
  sigs = collect(allkeys)
  println("All signatures: ", [vec(sig) for sig in sigs])

  filter!(sigs) do k
    sum(cm-> get(cm,k,0), cms) >= 20
  end
  return sigs
end

# getting the largest representative segment
function getRepresentativeSignatureRange(results::Vector, sig, r)
  println("Getting representative segment for sig: ", vec(sig))
  
  resultsSize = size(results, 1)
  sigCounter = 0
  rep = nothing
  for i in 1:resultsSize
    range = results[i]
    if (hasBirthVectors(range))
      sigRanges = getSignatureRanges(range, sig, r)
      if (sigRanges != UnitRange[])
        sigCounter += 1
        rep = sigRanges
      end
    end
  end
  return rep
end