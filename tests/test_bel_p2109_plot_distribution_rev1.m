classdef test_bel_p2109_plot_distribution_rev1 < matlab.unittest.TestCase
    %TEST_BEL_P2109_PLOT_DISTRIBUTION_REV1 Unit tests for bel_p2109_plot_distribution_rev1.
    %   Run with: runtests('test_bel_p2109_plot_distribution_rev1')

    methods (TestClassSetup)
        function addRepoToPath(testCase)
            repo_dir = fileparts(fileparts(mfilename("fullpath")));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(repo_dir));
        end
    end

    methods (Test)
        function returnsInvisibleFigure(testCase)
            fig = bel_p2109_plot_distribution_rev1(bel_p2109_distribution_rev1(3500), visible="off");
            testCase.addTeardown(@close, fig);
            testCase.verifyClass(fig, "matlab.ui.Figure");
            testCase.verifyEqual(string(fig.Visible), "off");
        end

        function oneLineInEachPanel(testCase)
            fig = bel_p2109_plot_distribution_rev1(bel_p2109_distribution_rev1(3500), visible="off");
            testCase.addTeardown(@close, fig);
            axes_list = findobj(fig, "Type", "axes");
            testCase.verifyEqual(numel(axes_list), 2);
            for k = 1:2
                testCase.verifyEqual(numel(findobj(axes_list(k), "Type", "line")), 1);
            end
        end

        function cdfPanelPlotsProbabilityOnY(testCase)
            fig = bel_p2109_plot_distribution_rev1(bel_p2109_distribution_rev1(3500), visible="off");
            testCase.addTeardown(@close, fig);
            axes_list = findobj(fig, "Type", "axes");
            ylims = vertcat(axes_list.YLim);
            testCase.verifyTrue(any(all(ylims == [0 1], 2)));
        end

        function validatedRangeMarkersAreDrawn(testCase)
            % The dashed CDF markers must sit at the validated range, 0.01 and 0.99.
            fig = bel_p2109_plot_distribution_rev1(bel_p2109_distribution_rev1(3500), visible="off");
            testCase.addTeardown(@close, fig);
            marks = findobj(fig, "Type", "constantline");
            testCase.verifyEqual(sort([marks.Value]), [0.01 0.99], "AbsTol", 1e-12);
        end

        function writesPng(testCase)
            folder = testCase.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
            png_path = fullfile(folder.Folder, "dist.png");
            fig = bel_p2109_plot_distribution_rev1(bel_p2109_distribution_rev1(3500), visible="off", png_path=png_path);
            testCase.addTeardown(@close, fig);
            testCase.verifyTrue(isfile(png_path));
        end

        function missingFieldErrors(testCase)
            d = rmfield(bel_p2109_distribution_rev1(3500), "pdf_per_db");
            testCase.verifyError(@() bel_p2109_plot_distribution_rev1(d, visible="off"), "bel_p2109:badDistribution");
        end

        function invalidVisibleErrors(testCase)
            d = bel_p2109_distribution_rev1(3500);
            testCase.verifyError(@() bel_p2109_plot_distribution_rev1(d, visible="maybe"), "MATLAB:validators:mustBeMember");
        end
    end
end
