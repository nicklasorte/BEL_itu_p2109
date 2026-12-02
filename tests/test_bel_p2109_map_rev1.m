classdef test_bel_p2109_map_rev1 < matlab.unittest.TestCase
    %TEST_BEL_P2109_MAP_REV1 Unit tests for bel_p2109_map_rev1.
    %   Run with: runtests('test_bel_p2109_map_rev1')

    methods (TestClassSetup)
        function addRepoToPath(testCase)
            repo_dir = fileparts(fileparts(mfilename("fullpath")));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(repo_dir));
        end
    end

    methods (Test)
        function returnsInvisibleFigure(testCase)
            fig = bel_p2109_map_rev1(visible="off");
            testCase.addTeardown(@close, fig);
            testCase.verifyClass(fig, "matlab.ui.Figure");
            testCase.verifyEqual(string(fig.Visible), "off");
        end

        function drawsFourPanelsAndOneColorbar(testCase)
            fig = bel_p2109_map_rev1(visible="off");
            testCase.addTeardown(@close, fig);
            testCase.verifyEqual(numel(findobj(fig, "Type", "contour")), 4);
            testCase.verifyEqual(numel(findobj(fig, "Type", "axes")), 4);
            testCase.verifyEqual(numel(findobj(fig, "Type", "colorbar")), 1);
        end

        function frequencyAxesAreLog(testCase)
            fig = bel_p2109_map_rev1(visible="off");
            testCase.addTeardown(@close, fig);
            axes_list = findobj(fig, "Type", "axes");
            testCase.verifyTrue(all(string({axes_list.XScale}) == "log"));
        end

        function panelsShareOneColorScale(testCase)
            fig = bel_p2109_map_rev1(visible="off");
            testCase.addTeardown(@close, fig);
            axes_list = findobj(fig, "Type", "axes");
            clims = vertcat(axes_list.CLim);
            testCase.verifySize(unique(clims, "rows"), [1 2]);
        end

        function plottedValuesMatchModel(testCase)
            % The top-right corner (f = 100000 MHz, first row) of each panel must
            % equal the model at that point. Panel order is not assumed.
            fig = bel_p2109_map_rev1(visible="off", p_fixed=0.5, theta_fixed=0);
            testCase.addTeardown(@close, fig);
            contours = findobj(fig, "Type", "contour");
            corner = arrayfun(@(c) c.ZData(1, end), contours);
            expected = [ ...
                bel_itu_p2109_rev1(100000, 0.5, 0, "traditional"), ...
                bel_itu_p2109_rev1(100000, 0.01, 0, "traditional"), ...
                bel_itu_p2109_rev1(100000, 0.5, 0, "thermally_efficient"), ...
                bel_itu_p2109_rev1(100000, 0.01, 0, "thermally_efficient")];
            testCase.verifyTrue(all(ismembertol(expected, corner, 1e-9)));
        end

        function writesPng(testCase)
            folder = testCase.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
            png_path = fullfile(folder.Folder, "bel_map.png");
            fig = bel_p2109_map_rev1(visible="off", png_path=png_path);
            testCase.addTeardown(@close, fig);
            testCase.verifyTrue(isfile(png_path));
            info = dir(png_path);
            testCase.verifyGreaterThan(info.bytes, 0);
        end

        function noPngWhenPathEmpty(testCase)
            folder = testCase.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
            fig = bel_p2109_map_rev1(visible="off");
            testCase.addTeardown(@close, fig);
            testCase.verifyEmpty(dir(fullfile(folder.Folder, "*.png")));
        end

        function probabilityOutOfRangeErrors(testCase)
            testCase.verifyError(@() bel_p2109_map_rev1(visible="off", p_fixed=1), "MATLAB:validators:mustBeLessThan");
        end

        function elevationOutOfRangeErrors(testCase)
            testCase.verifyError(@() bel_p2109_map_rev1(visible="off", theta_fixed=95), "MATLAB:validators:mustBeInRange");
        end

        function invalidVisibleErrors(testCase)
            testCase.verifyError(@() bel_p2109_map_rev1(visible="maybe"), "MATLAB:validators:mustBeMember");
        end
    end
end
