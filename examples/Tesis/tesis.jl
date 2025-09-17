# load experiments and plot cycling sigs

################################################################################################
# double well
# .2, 3
dwResults = SubsegmentResultReduced.(load("examples/PaperExperiments/dw-results.jld2", "dwResults"));
dw_r = 0.18
plotCyclingSignatures(dwResults, dw_r)

################################################################################################
# lorenz
# 8, 3
lorenzResults = SubsegmentResultReduced.(load("examples/PaperExperiments/lorenz-results.jld2", "lorenzResults"));
lorenz_r = 6
plotCyclingSignatures(lorenzResults, lorenz_r)

################################################################################################
# burkeshaw
# 5, 3
burkeshawResults_5_3 = SubsegmentResultReduced.(load("examples/Tesis/burkeshaw-results_5_3.jld2", "results"));
plotCyclingSignatures(burkeshawResults_5_3, 4)
plotSignaturesWithLegend(burkeshawResults_5_3, 1, 4; cutoff=20)
# 8, 3
burkeshawResults_8_3 = SubsegmentResultReduced.(load("examples/Tesis/burkeshaw-results_8_3.jld2", "results"));
plotCyclingSignatures(burkeshawResults_8_3, 5)
plotSignaturesWithLegend(burkeshawResults_8_3, 1, 5; cutoff=20)

################################################################################################
# roessler
# 4, 2
roesslerResults_4_2 = SubsegmentResultReduced.(load("examples/Tesis/roessler-results_4_2.jld2", "roesslerResults"));
plotCyclingSignatures(roesslerResults_4_2, 3)
plotSignaturesWithLegend(roesslerResults_4_2, 1, 3; cutoff=20)
# 5, 3
roesslerResults_5_3 = SubsegmentResultReduced.(load("examples/Tesis/roessler-results_5_3.jld2", "results"));
plotCyclingSignatures(roesslerResults_5_3, 4)
plotSignaturesWithLegend(roesslerResults_5_3, 1, 4; cutoff=20)

################################################################################################
# roessler three strips
# 4, 2
roesslerThreeResults_4_2 = SubsegmentResultReduced.(load("examples/Tesis/roesslerThree-results_4_2.jld2", "results"));
plotCyclingSignatures(roesslerThreeResults_4_2, 3)
plotSignaturesWithLegend(roesslerThreeResults_4_2, 1, 3; cutoff=20)
# 5, 3
roesslerThreeResults_5_3 = SubsegmentResultReduced.(load("examples/Tesis/roesslerThree-results_5_3.jld2", "results"));
plotCyclingSignatures(roesslerThreeResults_5_3, 4)
plotSignaturesWithLegend(roesslerThreeResults_5_3, 1, 4; cutoff=20)

################################################################################################
# shilkinov
# 15, 9
shilnikovResults_15_9 = SubsegmentResultReduced.(load("examples/Tesis/shilnikov-results_15_9.jld2", "results"));
plotCyclingSignatures(shilnikovResults_15_9, 12)
plotSignaturesWithLegend(shilnikovResults_15_9, 1, 12; cutoff=20)
# 15, 10
shilnikovResults_15_10 = SubsegmentResultReduced.(load("examples/Tesis/shilnikov-results_15_10.jld2", "results"));
plotCyclingSignatures(shilnikovResults_15_10, 10)
plotSignaturesWithLegend(shilnikovResults_15_10, 1, 12; cutoff=20)