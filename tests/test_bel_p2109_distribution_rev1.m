classdef test_bel_p2109_distribution_rev1 < matlab.unittest.TestCase
    %TEST_BEL_P2109_DISTRIBUTION_REV1 Unit tests for bel_p2109_distribution_rev1.
    %   Run with: runtests('test_bel_p2109_distribution_rev1')
    %
    %   Reference moments and percentiles come from adaptive quadrature over
    %   z ~ N(0,1) in Python (SciPy quad), not from this code.

    properties (TestParameter)
        building_type = struct("traditional", "traditional", "thermally_efficient", "thermally_efficient")
        f_mhz = struct("low", 500, "mid", 3500, "high", 28000)
    end

    methods (TestClassSetup)
        function addRepoToPath(testCase)
            repo_dir = fileparts(fileparts(mfilename("fullpath")));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(repo_dir));
        end
    end

    methods (Test)
        function momentsTraditionalOneGhz(testCase)
            d = bel_p2109_distribution_rev1(1000, 0, "traditional");
            testCase.verifyEqual(d.mean_db, 15.048578, "AbsTol", 1e-4);
            testCase.verifyEqual(d.std_db, 7.601458, "AbsTol", 1e-4);
            testCase.verifyEqual(d.median_db, 14.312813, "AbsTol", 1e-5);
        end

        function momentsThermallyEfficientWithElevation(testCase)
            d = bel_p2109_distribution_rev1(3500, 10, "thermally_efficient");
            testCase.verifyEqual(d.mean_db, 33.427672, "AbsTol", 1e-4);
            testCase.verifyEqual(d.std_db, 13.278651, "AbsTol", 1e-4);
            testCase.verifyEqual(d.median_db, 32.390778, "AbsTol", 1e-5);
        end

        function percentilesMatchQuadratureReference(testCase)
            d = bel_p2109_distribution_rev1(3500, 10, "thermally_efficient");
            expected = [7.665415 13.518291 17.027786 23.689903 32.390778 42.111645 51.295699 56.880159 67.430782].';
            testCase.verifyEqual(d.percentile_p, [0.01; 0.05; 0.1; 0.25; 0.5; 0.75; 0.9; 0.95; 0.99]);
            testCase.verifyEqual(d.percentile_db, expected, "AbsTol", 1e-5);
        end

        function percentilesMatchPointFunction(testCase, building_type, f_mhz)
            % Consistency with the tested single-point function.
            d = bel_p2109_distribution_rev1(f_mhz, 20, building_type);
            expected = bel_itu_p2109_rev1(f_mhz, d.percentile_p, 20, building_type);
            testCase.verifyEqual(d.percentile_db, expected, "AbsTol", 1e-10);
        end

        function pdfIntegratesToOne(testCase, building_type, f_mhz)
            % Invariant: loss increases with z, so integrate the PDF over loss_db.
            d = bel_p2109_distribution_rev1(f_mhz, 0, building_type);
            testCase.verifyEqual(trapz(d.loss_db, d.pdf_per_db), 1, "AbsTol", 1e-4);
        end

        function pdfIsConsistentWithCdf(testCase)
            % Invariant: the running integral of the PDF equals the CDF increase.
            d = bel_p2109_distribution_rev1(3500, 10, "thermally_efficient");
            running = cumtrapz(d.loss_db, d.pdf_per_db);
            testCase.verifyEqual(running, d.p - d.p(1), "AbsTol", 1e-4);
        end

        function cdfAndLossAreMonotone(testCase, building_type)
            d = bel_p2109_distribution_rev1(1000, 5, building_type);
            testCase.verifyGreaterThan(diff(d.p), 0);
            testCase.verifyGreaterThan(diff(d.loss_db), 0);
        end

        function pdfIsPositive(testCase)
            d = bel_p2109_distribution_rev1(1000, 5, "traditional");
            testCase.verifyGreaterThan(d.pdf_per_db, 0);
        end

        function gridIsSymmetric(testCase)
            d = bel_p2109_distribution_rev1(1000);
            testCase.verifyEqual(d.p(1) + d.p(end), 1, "AbsTol", 1e-12);
            testCase.verifyEqual(d.z(1), -d.z(end), "AbsTol", 1e-12);
        end

        function validatedMaskMatchesRange(testCase)
            d = bel_p2109_distribution_rev1(1000);
            expected = d.p >= 0.01 & d.p <= 0.99;
            testCase.verifyEqual(d.validated, expected);
            testCase.verifyClass(d.validated, "logical");
            testCase.verifyTrue(any(d.validated) && any(~d.validated));
        end

        function medianMatchesHalfProbability(testCase)
            d = bel_p2109_distribution_rev1(2400, 0, "traditional");
            testCase.verifyEqual(d.median_db, bel_itu_p2109_rev1(2400, 0.5, 0, "traditional"), "AbsTol", 1e-10);
        end

        function meanExceedsMedianForSkewedLoss(testCase)
            % Physics: the loss distribution has a long upper tail (the sum of
            % three power terms), so the mean exceeds the median here.
            d = bel_p2109_distribution_rev1(1000, 0, "traditional");
            testCase.verifyGreaterThan(d.mean_db, d.median_db);
        end

        function outputShapes(testCase)
            d = bel_p2109_distribution_rev1(2000, 0, "traditional", n_z=201);
            testCase.verifySize(d.z, [201 1]);
            testCase.verifySize(d.p, [201 1]);
            testCase.verifySize(d.loss_db, [201 1]);
            testCase.verifySize(d.pdf_per_db, [201 1]);
            testCase.verifySize(d.mean_db, [1 1]);
            testCase.verifySize(d.std_db, [1 1]);
            testCase.verifySize(d.median_db, [1 1]);
            testCase.verifySize(d.percentile_db, [9 1]);
        end

        function echoesInputs(testCase)
            d = bel_p2109_distribution_rev1(5000, -12, "thermally_efficient");
            testCase.verifyEqual(d.theta_deg, -12);
            testCase.verifyEqual(d.building_type, "thermally_efficient");
            testCase.verifyEqual(d.f_mhz, 5000);
        end

        function fieldContract(testCase)
            d = bel_p2109_distribution_rev1(1000);
            expected = {'f_mhz'; 'theta_deg'; 'building_type'; 'z'; 'p'; 'loss_db'; 'pdf_per_db'; ...
                'validated'; 'mean_db'; 'std_db'; 'median_db'; 'percentile_p'; 'percentile_db'};
            testCase.verifyEqual(fieldnames(d), expected);
        end

        function frequencyVectorErrors(testCase)
            % The distribution is for a single frequency.
            testCase.verifyError(@() bel_p2109_distribution_rev1([1000 2000]), "MATLAB:validation:IncompatibleSize");
        end

        function frequencyOutOfRangeErrors(testCase)
            testCase.verifyError(@() bel_p2109_distribution_rev1(50), "MATLAB:validators:mustBeInRange");
        end

        function elevationOutOfRangeErrors(testCase)
            testCase.verifyError(@() bel_p2109_distribution_rev1(1000, 100), "MATLAB:validators:mustBeInRange");
        end

        function unknownTypeErrors(testCase)
            testCase.verifyError(@() bel_p2109_distribution_rev1(1000, 0, "brick"), "MATLAB:validators:mustBeMember");
        end

        function nonPositiveZMaxErrors(testCase)
            testCase.verifyError(@() bel_p2109_distribution_rev1(1000, 0, "traditional", z_max=-1), "MATLAB:validators:mustBePositive");
        end

        function tooFewGridPointsErrors(testCase)
            testCase.verifyError(@() bel_p2109_distribution_rev1(1000, 0, "traditional", n_z=2), "MATLAB:validators:mustBeGreaterThanOrEqual");
        end
    end
end
