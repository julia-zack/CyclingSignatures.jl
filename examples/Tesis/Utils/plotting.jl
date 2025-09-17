using GeometryBasics
using Colors

######################################################################################################
######################################################################################################
# plot attractor points
function plotPoints(trajectorySpace::TrajectorySpace)
  points = getTrajectory(trajectorySpace).trajectory

  dim = getDimension(trajectorySpace)
  if (dim == 2)
    return plotPoints_2D(points)
  end

  return plotPoints_3D(points)
end

function plotPoints_2D(points::Matrix{Float64})
  fig = Figure()
  ax = Axis(fig[1, 1])
  scatter!(ax, points[1, :], points[2, :]; markersize=3, color=:black)
  return fig
end

function plotPoints_3D(points::Matrix{Float64})
  fig = Figure()
  ax = Axis3(fig[1, 1])
  scatter!(ax, points[1, :], points[2, :], points[3, :]; markersize=3, color=:black)
  return fig
end

######################################################################################################
######################################################################################################
# plot attractor tangent field
function plotTangentField(trajectorySpace::TrajectorySpace)
  from = 1
  to = getTrajectorySpaceSize(trajectorySpace)
  return plotTangentField(trajectorySpace, from, to)
end

function plotTangentField(trajectorySpace::TrajectorySpace, from::Int64, to::Int64)
  trajectoryPoints = getTrajectorySpaceTrajectoryPoints(trajectorySpace)[:, from:to]
  trajectoryVectors = getTrajectorySpaceTrajectoryVectors(trajectorySpace)[:, from:to]
  
  dim = getDimension(trajectorySpace)
  if (dim == 2)
    return plotTangentField_2D(trajectoryPoints, trajectoryVectors)
  end
  return plotTangentField_3D(trajectoryPoints, trajectoryVectors)
end

function plotTangentField_2D(trajectoryPoints::Matrix{Float64}, trajectoryVectors::Matrix{Float64})
  fig = Figure()
  ax = Axis(fig[1, 1])
  
  N = size(trajectoryPoints, 2)
  origins = [Point2f0(trajectoryPoints[1, i], trajectoryPoints[2, i]) for i in 1:N]
  scale = 0.01
  directions = [Vec2f0(trajectoryVectors[1, i], trajectoryVectors[2, i]) * scale for i in 1:N]
  
  scatter!(ax, trajectoryPoints[1, :], trajectoryPoints[2, :]; markersize=5, color=:black)
  arrows!(ax, origins, directions; linewidth=0.5, arrowsize=0.2, color=:blue)
  
  return fig
end

function plotTangentField_3D(trajectoryPoints::Matrix{Float64}, trajectoryVectors::Matrix{Float64})
  fig = Figure()
  ax = Axis3(fig[1, 1])
  
  # plotted points would overlap with plotted vectors so commenting this line
  #scatter!(ax, trajectoryPoints[1, :], trajectoryPoints[2, :], trajectoryPoints[3, :]; markersize=5, color=:black)
  
  N = size(trajectoryPoints, 2)
  scale = 0.2
  for i in 1:N
    p = Point3f0(trajectoryPoints[1, i], trajectoryPoints[2, i], trajectoryPoints[3, i])
    v = Vec3f0(trajectoryVectors[1, i], trajectoryVectors[2, i], trajectoryVectors[3, i]) * scale
    segment = [p, p + v]
    lines!(ax, segment; color=:blue, linewidth=1)
  end
  
  return fig
end

######################################################################################################
######################################################################################################
# plot simplified comparison space with or without grid boxes
function plotSimplifiedComparisonSpace(trajectorySpace::TrajectorySpace) 
  dim = getDimension(trajectorySpace)
  if (dim == 2)
    return plotSimplifiedComparisonSpace_2D(trajectorySpace)
  end
  
  return plotSimplifiedComparisonSpace_3D(trajectorySpace)
end

function plotSimplifiedComparisonSpace_2D(trajectorySpace::TrajectorySpace)
  fig = Figure()
  ax = Axis(fig[1, 1])
  
  boxSpace = getBoxSpace(trajectorySpace)
  comparisonSpacePoints = getPlotSimplifiedPoints(boxSpace)
  scatter!(ax, comparisonSpacePoints[1, :], comparisonSpacePoints[2, :]; markersize=10, color=:black)
  return fig
end

function plotSimplifiedComparisonSpace_3D(trajectorySpace::TrajectorySpace)
  fig = Figure()
  ax = Axis3(fig[1, 1])
  
  boxSpace = getBoxSpace(trajectorySpace)
  comparisonSpacePoints = getPlotSimplifiedPoints(boxSpace)
  scatter!(ax, comparisonSpacePoints[1, :], comparisonSpacePoints[2, :], comparisonSpacePoints[3, :]; markersize=12, color=:black)
  return fig
end

function plotSimplifiedComparisonSpaceWithGridBoxes(trajectorySpace::TrajectorySpace)
  dim = getDimension(trajectorySpace)
  if (dim == 2)
    return plotSimplifiedComparisonSpaceWithGridBoxes_2D(trajectorySpace)
  end
  
  return plotSimplifiedComparisonSpaceWithGridBoxes_3D(trajectorySpace)
end

function plotSimplifiedComparisonSpaceWithGridBoxes_2D(trajectorySpace::TrajectorySpace)
  fig = Figure()
  ax = Axis(fig[1, 1])
  
  boxSpace = getBoxSpace(trajectorySpace)
  
  # plot grid boxes
  gridPoints = boxSpace.X
  boxSize = 1 # hardcoding this value so its better scaled in the plot
  half_box = boxSize / 2
  for i in 1:size(gridPoints, 2)
    xc, yc = gridPoints[:, i]
    rect = Rect(xc - half_box, yc - half_box, boxSize, boxSize)
    poly!(ax, rect, color=:gray90, strokecolor=:gray60, strokewidth=1)

    x0, y0 = xc - half_box, yc - half_box
    x1, y1 = xc + half_box, yc + half_box
    edges_2d = [
        (x0, y0), (x1, y0), (x1, y1), (x0, y1), (x0, y0)
    ]
    lines!(ax, Point2f.(edges_2d), color=:gray30, linewidth=1)
  end
  
  # plot comparison space points
  comparisonSpacePoints = getPlotSimplifiedPoints(boxSpace)
  scatter!(ax, comparisonSpacePoints[1, :], comparisonSpacePoints[2, :]; markersize=5, color=:black)
  return fig
end

function plotSimplifiedComparisonSpaceWithGridBoxes_3D(trajectorySpace::TrajectorySpace)
  fig = Figure()
  ax = Axis3(fig[1, 1])
  
  boxSpace = getBoxSpace(trajectorySpace)
  # plot comparison space points
  comparisonSpacePoints = getPlotSimplifiedPoints(boxSpace)
  scatter!(ax, comparisonSpacePoints[1, :], comparisonSpacePoints[2, :], comparisonSpacePoints[3, :]; markersize=8, color=:black)
  
  # plot grid cubes
  gridPoints = boxSpace.X
  cube_size = 0.5 # hardcoding this value so its better scaled in the plot
  half_cube = cube_size / 2
  for i in 1:size(gridPoints, 2)
    xc, yc, zc = gridPoints[:, i]
    cubo = FRect3D(Point3f(xc - half_cube, yc - half_cube, zc - half_cube),
                   Vec3f(cube_size, cube_size, cube_size))
    mesh!(ax, cubo, color=(:gray90, 0.2), transparency=true, shading=false)
    x0, y0, z0 = xc - half_cube, yc - half_cube, zc - half_cube
    x1, y1, z1 = xc + half_cube, yc + half_cube, zc + half_cube
    edges = [
        (x0,y0,z0), (x1,y0,z0), (x1,y1,z0), (x0,y1,z0), (x0,y0,z0),
        (x0,y0,z1), (x1,y0,z1), (x1,y1,z1), (x0,y1,z1), (x0,y0,z1),
        (x0,y0,z0), (x0,y0,z1),
        (x1,y0,z0), (x1,y0,z1),
        (x1,y1,z0), (x1,y1,z1),
        (x0,y1,z0), (x0,y1,z1)
    ]
    lines!(ax, Point3f.(edges), color=:gray30, linewidth=1)
  end

  return fig
end

######################################################################################################
######################################################################################################
# plot comparison space
function plotComparisonSpace(trajectorySpace::TrajectorySpace)
  dim = getDimension(trajectorySpace)

  if (dim == 2)
    return plotComparisonSpace_2D(trajectorySpace)
  end
  
  return plotComparisonSpace_3D(trajectorySpace)
end

function plotComparisonSpace_2D(trajectorySpace::TrajectorySpace)
  fig = Figure()
  ax = Axis(fig[1, 1])
  
  boxSpace = getBoxSpace(trajectorySpace)
  comparisonSpacePoints = getPlotPoints(boxSpace)
  scatter!(ax, comparisonSpacePoints[1, :], comparisonSpacePoints[2, :]; markersize=10, color=:black)
  return fig
end

function plotComparisonSpace_3D(trajectorySpace::TrajectorySpace)
  fig = Figure()
  ax = Axis3(fig[1, 1])
  
  boxSpace = getBoxSpace(trajectorySpace)
  comparisonSpacePoints = getPlotPoints(boxSpace)
  scatter!(ax, comparisonSpacePoints[1, :], comparisonSpacePoints[2, :], comparisonSpacePoints[3, :]; markersize=10, color=:black)
  return fig
end

function plotComparisonSpaceWithGridBoxes(trajectorySpace::TrajectorySpace)
  dim = getDimension(trajectorySpace)

  if (dim == 2)
    return plotComparisonSpaceWithGridBoxes_2D(trajectorySpace)
  end
  
  return plotComparisonSpaceWithGridBoxes_3D(trajectorySpace)
end

function plotComparisonSpaceWithGridBoxes_2D(trajectorySpace::TrajectorySpace)
  fig = Figure()
  ax = Axis(fig[1, 1])
  
  boxSpace = getBoxSpace(trajectorySpace)
  
  # plot grid boxes
  gridPoints = boxSpace.X
  gridVectors = boxSpace.VF
  boxSize = boxSpace.boxsize
  sbSize = boxSpace.sphereBundleRadius
  half_box = boxSize / 2
  for i in 1:size(gridPoints, 2)
    xc, yc = gridPoints[:, i]
    # rect = Rect(xc - half_box, yc - half_box, boxSize, boxSize)
    # poly!(ax, rect, color=:gray90, strokecolor=:gray60, strokewidth=1)

    x0, y0 = xc - half_box, yc - half_box
    x1, y1 = xc + half_box, yc + half_box
    x .+ offset .* y
    edges_2d = [
        (x0, y0), (x1, y0), (x1, y1), (x0, y1), (x0, y0)
    ]
    lines!(ax, Point2f.(edges_2d), color=:gray30, linewidth=1)
  end
  
  # plot comparison space points
  comparisonSpacePoints = getPlotPoints(boxSpace)
  scatter!(ax, comparisonSpacePoints[1, :], comparisonSpacePoints[2, :]; markersize=10, color=:black)
  return fig
end

function plotComparisonSpaceWithGridBoxes_3D(trajectorySpace::TrajectorySpace)
  fig = Figure()
  ax = Axis3(fig[1, 1])
  
  boxSpace = getBoxSpace(trajectorySpace)
  
  # plot grid cubes
  gridPoints = boxSpace.X
  cube_size = boxSpace.boxsize * .1
  half_cube = cube_size / 2
  for i in 1:size(gridPoints, 2)
    xc, yc, zc = gridPoints[:, i]
    cubo = FRect3D(Point3f(xc - half_cube, yc - half_cube, zc - half_cube),
                   Vec3f(cube_size, cube_size, cube_size))
    mesh!(ax, cubo, color=(:gray90, 0.2), transparency=true, shading=false)
    x0, y0, z0 = xc - half_cube, yc - half_cube, zc - half_cube
    x1, y1, z1 = xc + half_cube, yc + half_cube, zc + half_cube
    edges = [
        (x0,y0,z0), (x1,y0,z0), (x1,y1,z0), (x0,y1,z0), (x0,y0,z0),
        (x0,y0,z1), (x1,y0,z1), (x1,y1,z1), (x0,y1,z1), (x0,y0,z1),
        (x0,y0,z0), (x0,y0,z1),
        (x1,y0,z0), (x1,y0,z1),
        (x1,y1,z0), (x1,y1,z1),
        (x0,y1,z0), (x0,y1,z1)
    ]
    lines!(ax, Point3f.(edges), color=:gray30, linewidth=1)
  end

  # plot comparison space points
  comparisonSpacePoints = getPlotPoints(boxSpace)
  scatter!(ax, comparisonSpacePoints[1, :], comparisonSpacePoints[2, :], comparisonSpacePoints[3, :]; markersize=8, color=:black)
  return fig
end

######################################################################################################
######################################################################################################
# plot comparison space tangent field with or without grid boxes
function plotComparisonSpaceTangentField(trajectorySpace::TrajectorySpace)
  dim = getDimension(trajectorySpace)

  if (dim == 2)
    return plotComparisonSpaceTangentField_2D(trajectorySpace)
  end
  
  return plotComparisonSpaceTangentField_3D(trajectorySpace)
end

function plotComparisonSpaceTangentField_2D(trajectorySpace::TrajectorySpace)
  fig = Figure()
  ax = Axis(fig[1, 1])

  sphereBundleVectorField = getSphereBundleTangentField(trajectorySpace)

  N = size(sphereBundleVectorField, 2)
  sphereBundlePoints = sphereBundleVectorField[1:2, :]
  sphereBundleVectors = sphereBundleVectorField[3:4, :]
  origins = [Point2f0(sphereBundlePoints[1, i], sphereBundlePoints[2, i]) for i in 1:N]
  scale = 0.1
  directions = [Vec2f0(sphereBundleVectors[1, i], sphereBundleVectors[2, i]) * scale for i in 1:N]
  
  scatter!(ax, sphereBundlePoints[1, :], sphereBundlePoints[2, :]; markersize=5, color=:black)
  arrows!(ax, origins, directions; linewidth=0.5, arrowsize=0.2, color=:blue)
  return fig
end

function plotComparisonSpaceTangentField_3D(trajectorySpace::TrajectorySpace)
  fig = Figure()
  ax = Axis3(fig[1, 1])

  sphereBundleVectorField = getSphereBundleTangentField(trajectorySpace)
  sphereBundlePoints = sphereBundleVectorField[1:3, :]
  sphereBundleVectors = sphereBundleVectorField[4:6, :]

  N = size(sphereBundlePoints, 2)
  scale = 0.05
  for i in 1:N
    origin = Point3f0(sphereBundlePoints[1, i], sphereBundlePoints[2, i], sphereBundlePoints[3, i])
    direction = Vec3f0(sphereBundleVectors[1, i], sphereBundleVectors[2, i], sphereBundleVectors[3, i]) * scale
    segment = [origin, origin + direction]
    lines!(ax, segment; color=:blue, linewidth=2)
  end
  
  return fig
end

################
# with grid boxes
function plotComparisonSpaceTangentFieldWithGridBoxes(trajectorySpace::TrajectorySpace)
  dim = getDimension(trajectorySpace)

  if (dim == 2)
    return plotComparisonSpaceTangentFieldWithGridBoxes_2D(trajectorySpace)
  end
  
  return plotComparisonSpaceTangentFieldWithGridBoxes_3D(trajectorySpace)
end

function plotComparisonSpaceTangentFieldWithGridBoxes_2D(trajectorySpace::TrajectorySpace)
  fig = Figure()
  ax = Axis(fig[1, 1])

  boxSpace = getBoxSpace(trajectorySpace)
  # plot grid boxes
  gridPoints = boxSpace.X
  box_size = boxSpace.boxsize
  half_box = box_size / 2
  for i in 1:size(gridPoints, 2)
    xc, yc = gridPoints[:, i]
    rect = Rect(xc - half_box, yc - half_box, box_size, box_size)
    poly!(ax, rect, color=:gray90, strokecolor=:gray60, strokewidth=1)

    x0, y0 = xc - half_box, yc - half_box
    x1, y1 = xc + half_box, yc + half_box
    edges_2d = [
        (x0, y0), (x1, y0), (x1, y1), (x0, y1), (x0, y0)
    ]
    lines!(ax, Point2f.(edges_2d), color=:gray30, linewidth=1)
  end
  
  sphereBundleVectorField = getSphereBundleTangentField(trajectorySpace)

  N = size(sphereBundleVectorField, 2)
  sphereBundlePoints = sphereBundleVectorField[1:2, :]
  sphereBundleVectors = sphereBundleVectorField[3:4, :]
  origins = [Point2f0(sphereBundlePoints[1, i], sphereBundlePoints[2, i]) for i in 1:N]
  scale = 0.1
  directions = [Vec2f0(sphereBundleVectors[1, i], sphereBundleVectors[2, i]) * scale for i in 1:N]
  
  scatter!(ax, sphereBundlePoints[1, :], sphereBundlePoints[2, :]; markersize=5, color=:black)
  arrows!(ax, origins, directions; linewidth=0.5, arrowsize=0.2, color=:blue)
  return fig
end

# sin grid boxes probb porque no se ve nada si no
function plotComparisonSpaceTangentFieldWithGridBoxes_3D(trajectorySpace::TrajectorySpace)
  fig = Figure()
  ax = Axis3(fig[1, 1])

  # plot grid cubes
  boxSpace = getBoxSpace(trajectorySpace)
  gridPoints = boxSpace.X
  cube_size = boxSpace.boxsize
  half_cube = cube_size / 2
  for i in 1:size(gridPoints, 2)
    xc, yc, zc = gridPoints[:, i]
    cubo = FRect3D(Point3f(xc - half_cube, yc - half_cube, zc - half_cube),
                   Vec3f(cube_size, cube_size, cube_size))
    mesh!(ax, cubo, color=(:gray90, 0.2), transparency=true, shading=false)
    x0, y0, z0 = xc - half_cube, yc - half_cube, zc - half_cube
    x1, y1, z1 = xc + half_cube, yc + half_cube, zc + half_cube
    edges = [
        (x0,y0,z0), (x1,y0,z0), (x1,y1,z0), (x0,y1,z0), (x0,y0,z0),
        (x0,y0,z1), (x1,y0,z1), (x1,y1,z1), (x0,y1,z1), (x0,y0,z1),
        (x0,y0,z0), (x0,y0,z1),
        (x1,y0,z0), (x1,y0,z1),
        (x1,y1,z0), (x1,y1,z1),
        (x0,y1,z0), (x0,y1,z1)
    ]
    lines!(ax, Point3f.(edges), color=:gray30, linewidth=1)
  end
  
  sphereBundleVectorField = getSphereBundleTangentField(trajectorySpace)
  sphereBundlePoints = sphereBundleVectorField[1:3, :]
  sphereBundleVectors = sphereBundleVectorField[4:6, :]

  N = size(sphereBundlePoints, 2)
  scale = 0.05
  for i in 1:N
    origin = Point3f0(sphereBundlePoints[1, i], sphereBundlePoints[2, i], sphereBundlePoints[3, i])
    direction = Vec3f0(sphereBundleVectors[1, i], sphereBundleVectors[2, i], sphereBundleVectors[3, i]) * scale
    segment = [origin, origin + direction]
    lines!(ax, segment; color=:blue, linewidth=3.0)
  end
  
  return fig
end

######################################################################################################
######################################################################################################
# plot cycling signatures
function plotCyclingSignatures(results::Vector, rthickening::Real)
  trajSpace = getTrajectorySpace(results[1].experiment)
  dim = getDimension(trajSpace)

  if (dim == 2)
    return plotCyclingSignatures_2D(results, rthickening)
  end

  return plotCyclingSignatures_3D(results, rthickening)
end

function plotCyclingSignatures_2D(results::Vector, rthickening::Real)
  fig = Figure()
  ax = Axis(fig[1,1])
  
  traj = getTrajectory(getTrajectorySpace(results[1].experiment))
  npoints = min(size(traj.trajectory, 2), 50000)
  background_pts = get(traj, 1:npoints)[1:2,:]
  scatter!(ax, background_pts[1, :], background_pts[2, :], markersize=0.5, color=:gray50)

  sigs = getSigsWithEnoughAppearences(results, rthickening)
  println("Signatures with enough appearences: ", [vec(sig) for sig in sigs])
  
  amountOfSigs = size(sigs, 1)
  colors = [:blue, :red, :green, :yellow, :purple]
  for j in 1:amountOfSigs
    customColor = colors[j]
    sig = sigs[j]
    try 
      signatureRanges = getRepresentativeSignatureRange(results, sig, rthickening)
      segment = get(traj, signatureRanges[1])
      segmentPoints = segment[1:2,:]
      segmentVectors = segment[3:4,:]
      
      N = size(segment, 2)
      scale = 0.03
      for i in 1:N
        p = Point2f0(segmentPoints[1, i], segmentPoints[2, i])
        v = Vec2f0(segmentVectors[1, i], segmentVectors[2, i]) * scale
        arrow = [p, p + v]
        lines!(ax, arrow; color = customColor, linewidth=3)
      end
    catch e
      println(e)
    end
  end

  return fig
end

function plotCyclingSignatures_3D(results::Vector, rthickening::Int64)
  fig = Figure()
  ax = Axis3(fig[1,1])

  traj = getTrajectory(getTrajectorySpace(results[1].experiment))
  npoints = min(size(traj.trajectory, 2), 100000) # 100000 points is more than enough for the time series
  background_pts = get(traj, 1:npoints)[1:3,:]
  scatter!(ax, background_pts[1, :], background_pts[2, :], background_pts[3, :], markersize=0.3, color=:gray80)

  sigs = getSigsWithEnoughAppearences(results, rthickening)
  println("Signatures with enough appearences: ", [vec(sig) for sig in sigs])
  
  amountOfSigs = size(sigs, 1)
  colors = [:blue, :red, :green, :yellow, :purple]
  for j in 1:amountOfSigs
    customColor = colors[j]
    sig = sigs[j]
    try
      signatureRanges = getRepresentativeSignatureRange(results, sig, rthickening)
      segment = get(traj, signatureRanges[1])
      segmentPoints = segment[1:3,:]
      vectors = segment[4:6,:]
      
      N = size(segment, 2)
      scale = 0.05
      for i in 1:N
        p = Point3f0(segmentPoints[1, i], segmentPoints[2, i], segmentPoints[3, i])
        v = Vec3f0(vectors[1, i], vectors[2, i], vectors[3, i]) * scale
        arrow = [p, p + v]
        lines!(ax, arrow; color = customColor, linewidth=5)
      end
    catch e
      println(e)
    end
  end

  return fig
end

function hasBirthVectors(subsegmentResult::SubsegmentResultReduced)
  emptyVector = []
  birthVectors = subsegmentResult.birthVectors
  for birthVector in birthVectors
    if birthVector != emptyVector
      return true
    end
  end
  return false
end

######################################################################################################
######################################################################################################
# plot comparison space complex
function plotComparisonSpaceComplex_2D(trajectorySpace::TrajectorySpace)
  fig = Figure()
  ax = Axis(fig[1, 1])

  boxSpace = getBoxSpace(trajectorySpace)
  plotPoints = getPlotPoints(boxSpace)

  SB_pts = getSphereBundleVectorField(trajectorySpace)
  SB_pts_X = SB_pts[1:2,:]
  scatter!(ax, SB_pts_X[1, :], SB_pts_X[2, :], markersize=10, color=:red)
  scatter!(ax, plotPoints[1, :], plotPoints[2, :], markersize=10, color=:blue)

  dm_pts = sphereBundleDistanceMatrix(SB_pts)
  cplx, h1_gen, h1 = boxSpaceH1Info(dm_pts)

  triangles = cplx.cells[2]
  plotTriangles(SB_pts_X, triangles)
  edges = cplx.cells[1]
  plotEdges(SB_pts_X, edges)

  return fig
end

function plotEdges(sphereBundlePoints::Matrix{Int64}, edges::Vector{Simplex})
  already_used = []

  for s in edges
    i, j = s.vertices[1], s.vertices[2]
    p1 = Point2f0(sphereBundlePoints[1, i], sphereBundlePoints[2, i])
    p2 = Point2f0(sphereBundlePoints[1, j], sphereBundlePoints[2, j])

    edge = sort([p1, p2])
    if !(edge in already_used)
      linesegments!(ax, [p1, p2]; color=:blue, linewidth=1.0)
      push!(already_used, edge)
    end
  end
end

function plotTriangles(sphereBundlePoints::Matrix{Int64}, triangles::Vector{Simplex})
  already_used = []

  for s in triangles
    i, j, k = s.vertices[1], s.vertices[2], s.vertices[3]
    p1 = Point2f0(sphereBundlePoints[1, i], sphereBundlePoints[2, i])
    p2 = Point2f0(sphereBundlePoints[1, j], sphereBundlePoints[2, j])
    p3 = Point2f0(sphereBundlePoints[1, k], sphereBundlePoints[2, k])

    triangle = sort([p1, p2, p3])  # ordena para evitar duplicados por permutación
    if !(triangle in already_used)
      poly!(ax, [p1, p2, p3]; color=RGBA(0.8, 0.9, 1.0, 0.4), strokewidth=0)
      push!(already_used, triangle)
    end
  end
end

function plotComparisonSpaceComplex_3D(trajectorySpace::TrajectorySpace)
  fig = Figure()
  ax = Axis3(fig[1, 1])
  SB_pts = getSphereBundleVectorField(trajectorySpace)
  SB_pts_X = SB_pts[1:3,:]

  dm_pts = sphereBundleDistanceMatrix(SB_pts)
  cplx, h1_gen, h1 = boxSpaceH1Info(dm_pts)

  # positions = [Point3f0(SB_pts_X[:, i]) for i in 1:size(SB_pts_X, 2)]
  # faces = hcat([t.vertices for t in triangles]...) .- 1
  
  # mesh!(ax, positions, faces; color=RGBA(0.5, 0.5, 1.0, 0.3))
  triangles = cplx.cells[2]
  for t in triangles
    i, j, k = t.vertices[1], t.vertices[2], t.vertices[3]
    p1 = Point3f0(SB_pts_X[1, i], SB_pts_X[2, i], SB_pts_X[3, i])
    p2 = Point3f0(SB_pts_X[1, j], SB_pts_X[2, j], SB_pts_X[3, j])
    p3 = Point3f0(SB_pts_X[1, k], SB_pts_X[2, k], SB_pts_X[3, k])
    poly!(ax, [p1, p2, p3]; color=RGBA(0.5, 0.5, 1.0, 0.3), strokewidth=0)
    println("plot")
  end

  edges = cplx.cells[1]
  for s in edges
    i, j = s.vertices[1], s.vertices[2]
    p1 = Point3f0(SB_pts_X[1, i], SB_pts_X[2, i], SB_pts_X[3, i])
    p2 = Point3f0(SB_pts_X[1, j], SB_pts_X[2, j], SB_pts_X[3, j])
    linesegments!(ax, [p1, p2]; color=:black, linewidth=1.0)
    println("plotline")
  end
  return fig
end