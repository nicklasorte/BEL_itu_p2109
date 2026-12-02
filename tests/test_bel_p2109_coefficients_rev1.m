classdef test_bel_p2109_coefficients_rev1 < matlab.unittest.TestCase
    %TEST_BEL_P2109_COEFFICIENTS_REV1 Unit tests for bel_p2109_coefficients_rev1.
    %   Run with: runtests('test_bel_p2109_coefficients_rev1')

    properties (Constant)
        FieldNames = {'r'; 's'; 't'; 'u'; 'v'; 'w'; 'x'; 'y'; 'z'}
    end

    methods (TestClassSetup)
        function addRepoToPath(testCase)
            repo_dir = fileparts(fileparts(mfilename("fullpath")));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(repo_dir));
        end
    end

    methods (Test)
        function traditionalMatchesTable1(testCase)
            % Known value: Table 1 of Rec. ITU-R P.2109-2, traditional row.
            c = bel_p2109_coefficients_rev1("traditional");
            actual = [c.r c.s c.t c.u c.v c.w c.x c.y c.z];
            testCase.verifyEqual(actual, [12.64 3.72 0.96 9.6 2.0 9.1 -3.0 4.5 -2.0], "AbsTol", 1e-12);
        end

        function thermallyEfficientMatchesTable1(testCase)
            % Known value: Table 1 of Rec. ITU-R P.2109-2, thermally-efficient row.
            c = bel_p2109_coefficients_rev1("thermally_efficient");
            actual = [c.r c.s c.t c.u c.v c.w c.x c.y c.z];
            testCase.verifyEqual(actual, [28.19 -3.00 8.48 13.5 3.8 27.8 -2.9 9.4 -2.1], "AbsTol", 1e-12);
        end

        function fieldNamesAndOrder(testCase)
            % Output contract: nine fields, in table order.
            c = bel_p2109_coefficients_rev1("traditional");
            testCase.verifyEqual(fieldnames(c), testCase.FieldNames);
        end

        function outputContract(testCase)
            c = bel_p2109_coefficients_rev1("thermally_efficient");
            testCase.verifyClass(c, "struct");
            testCase.verifySize(c, [1 1]);
            values = struct2cell(c);
            testCase.verifyTrue(all(cellfun(@(v) isa(v, "double") && isscalar(v), values)));
        end

        function acceptsCharInput(testCase)
            % A char vector converts to a string scalar through the arguments block.
            testCase.verifyEqual(bel_p2109_coefficients_rev1('traditional'), ...
                bel_p2109_coefficients_rev1("traditional"));
        end

        function unknownTypeErrors(testCase)
            testCase.verifyError(@() bel_p2109_coefficients_rev1("brick"), "MATLAB:validators:mustBeMember");
        end
    end
end
