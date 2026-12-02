classdef test_bel_itu_p2109_rev1 < matlab.unittest.TestCase
    %TEST_BEL_ITU_P2109_REV1 Unit tests for bel_itu_p2109_rev1.
    %   Run with: runtests('test_bel_itu_p2109_rev1')
    %
    %   Known values were computed independently in Python (NumPy and SciPy
    %   norm.ppf) from Eq. 1 to 10 of Rec. ITU-R P.2109-2, not with this code.

    properties (TestParameter)
        building_type = struct("traditional", "traditional", "thermally_efficient", "thermally_efficient")
    end

    methods (TestClassSetup)
        function addRepoToPath(testCase)
            repo_dir = fileparts(fileparts(mfilename("fullpath")));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(repo_dir));
        end
    end

    methods (Static)
        function loss_db = sweep(f_mhz, p, theta_deg, building_type)
            % Evaluate the single-frequency function over a frequency grid.
            % Column k is the loss at f_mhz(k).
            first = bel_itu_p2109_rev1(f_mhz(1), p, theta_deg, building_type);
            loss_db = zeros(numel(first), numel(f_mhz));
            for k = 1:numel(f_mhz)
                loss_db(:, k) = reshape(bel_itu_p2109_rev1(f_mhz(k), p, theta_deg, building_type), [], 1);
            end
        end
    end

    methods (Test)
        function medianOneGhzTraditional(testCase)
            % p = 0.5 gives F^-1 = 0, so A = 12.64, B = 9.1, C = -3.
            testCase.verifyEqual(bel_itu_p2109_rev1(1000, 0.5, 0, "traditional"), 14.312813, "AbsTol", 1e-5);
        end

        function knownValueWithElevation(testCase)
            testCase.verifyEqual(bel_itu_p2109_rev1(3500, 0.9, 10, "thermally_efficient"), 51.295699, "AbsTol", 1e-5);
        end

        function knownValueLowProbability(testCase)
            testCase.verifyEqual(bel_itu_p2109_rev1(500, 0.1, 0, "traditional"), 5.727924, "AbsTol", 1e-5);
        end

        function knownValueSteepLowTail(testCase)
            testCase.verifyEqual(bel_itu_p2109_rev1(10000, 0.01, 45, "traditional"), 4.048823, "AbsTol", 1e-5);
        end

        function knownValueHighTail(testCase)
            testCase.verifyEqual(bel_itu_p2109_rev1(28000, 0.99, 30, "thermally_efficient"), 92.166673, "AbsTol", 1e-5);
        end

        function knownValueTopOfRange(testCase)
            testCase.verifyEqual(bel_itu_p2109_rev1(100000, 0.5, 0, "thermally_efficient"), 56.111691, "AbsTol", 1e-5);
        end

        function knownValueBottomOfRange(testCase)
            testCase.verifyEqual(bel_itu_p2109_rev1(80, 0.5, 0, "traditional"), 14.346657, "AbsTol", 1e-5);
        end

        function oneSigmaQuantile(testCase)
            % p = Phi(1) must give F^-1(p) = 1, so A = sigma1 + mu1 at 1000 MHz.
            [~, terms] = bel_itu_p2109_rev1(1000, 0.8413447460685429, 0, "traditional");
            testCase.verifyEqual(terms.a_db, 12.64 + 9.6, "AbsTol", 1e-6);
            testCase.verifyEqual(terms.b_db, 9.1 + 4.5, "AbsTol", 1e-6);
        end

        function matchesDirectLinearSum(testCase)
            % Cross-check against an explicit 10*log10 of powers.
            [loss_db, terms] = bel_itu_p2109_rev1(2000, 0.7, 15, "traditional");
            expected = 10 * log10(10 ^ (0.1 * terms.a_db) + 10 ^ (0.1 * terms.b_db) + 10 ^ (-0.3));
            testCase.verifyEqual(loss_db, expected, "RelTol", 1e-12);
        end

        function floorIsMinusThreeDb(testCase, building_type)
            % Invariant: the C = -3 dB term is always in the sum, so loss > -3 dB.
            f_mhz = min(max(logspace(log10(80), 5, 50), 80), 100000);
            loss_db = test_bel_itu_p2109_rev1.sweep(f_mhz, [0.01; 0.5; 0.99], 0, building_type);
            testCase.verifyGreaterThan(loss_db, -3);
        end

        function increasesWithProbability(testCase, building_type)
            % Invariant: a higher not-exceeded probability means a higher loss.
            f_mhz = min(max(logspace(log10(80), 5, 40), 80), 100000);
            loss_db = test_bel_itu_p2109_rev1.sweep(f_mhz, linspace(0.01, 0.99, 99).', 0, building_type);
            testCase.verifyGreaterThan(diff(loss_db, 1, 1), 0);
        end

        function increasesWithElevation(testCase, building_type)
            % Invariant: L_e = 0.212*|theta| only adds loss.
            f_mhz = min(max(logspace(log10(80), 5, 40), 80), 100000);
            loss_db = test_bel_itu_p2109_rev1.sweep(f_mhz, 0.5, (0:10:90).', building_type);
            testCase.verifyGreaterThan(diff(loss_db, 1, 1), 0);
        end

        function elevationSignDoesNotMatter(testCase)
            testCase.verifyEqual(bel_itu_p2109_rev1(3500, 0.5, -25, "traditional"), ...
                bel_itu_p2109_rev1(3500, 0.5, 25, "traditional"), "AbsTol", 1e-12);
        end

        function thermallyEfficientExceedsTraditional(testCase)
            % Physics: foil-backed, metallised buildings lose more across the Rec. range.
            f_mhz = min(max(logspace(log10(80), 5, 100), 80), 100000);
            prob = [0.01; 0.5; 0.99];
            trad = test_bel_itu_p2109_rev1.sweep(f_mhz, prob, 0, "traditional");
            eff = test_bel_itu_p2109_rev1.sweep(f_mhz, prob, 0, "thermally_efficient");
            testCase.verifyGreaterThan(eff, trad);
        end

        function probabilityAndElevationBroadcast(testCase)
            % An M-by-1 p and a 1-by-N theta give an M-by-N result.
            loss_db = bel_itu_p2109_rev1(2000, [0.1; 0.5; 0.9], [0 15 30 45], "traditional");
            testCase.verifySize(loss_db, [3 4]);
            testCase.verifyClass(loss_db, "double");
        end

        function scalarInputsGiveScalarLoss(testCase)
            testCase.verifySize(bel_itu_p2109_rev1(2000, 0.5), [1 1]);
        end

        function elementMatchesScalarCall(testCase)
            % A grid element equals the scalar call for the same inputs.
            grid = bel_itu_p2109_rev1(3500, [0.1; 0.9], [0 10 20], "thermally_efficient");
            testCase.verifyEqual(grid(2, 2), bel_itu_p2109_rev1(3500, 0.9, 10, "thermally_efficient"), "AbsTol", 1e-12);
        end

        function defaultsAreHorizontalTraditional(testCase)
            testCase.verifyEqual(bel_itu_p2109_rev1(3500, 0.5), ...
                bel_itu_p2109_rev1(3500, 0.5, 0, "traditional"), "AbsTol", 1e-12);
        end

        function termsOutputContract(testCase)
            [~, terms] = bel_itu_p2109_rev1(2000, [0.1; 0.9], 0, "traditional");
            testCase.verifyEqual(fieldnames(terms), {'a_db'; 'b_db'; 'c_db'; 'sigma1'; 'sigma2'; 'dloss_dz'});
            testCase.verifySize(terms.a_db, [2 1]);
            testCase.verifySize(terms.dloss_dz, [2 1]);
            testCase.verifyEqual(terms.c_db, -3.0);
        end

        function agreesWithToolboxReference(testCase)
            % Cross-check against norminv and pow2db/db2pow, the toolbox route.
            testCase.assumeNotEmpty(which("norminv"));
            testCase.assumeNotEmpty(which("pow2db"));
            prob = linspace(0.01, 0.99, 25).';
            [mu1, sigma1, mu2, sigma2] = bel_p2109_mu_sigma_rev1(3500, 12, "thermally_efficient");
            z = norminv(prob);
            expected = pow2db(db2pow(z .* sigma1 + mu1) + db2pow(z .* sigma2 + mu2) + db2pow(-3.0));
            actual = bel_itu_p2109_rev1(3500, prob, 12, "thermally_efficient");
            testCase.verifyEqual(actual, expected, "AbsTol", 1e-10);
        end

        function frequencyBelowRangeErrors(testCase)
            testCase.verifyError(@() bel_itu_p2109_rev1(50, 0.5), "MATLAB:validators:mustBeInRange");
        end

        function frequencyAboveRangeErrors(testCase)
            testCase.verifyError(@() bel_itu_p2109_rev1(150000, 0.5), "MATLAB:validators:mustBeInRange");
        end

        function frequencyVectorErrors(testCase)
            % The model takes a single frequency.
            testCase.verifyError(@() bel_itu_p2109_rev1([1000 2000], 0.5), "MATLAB:validation:IncompatibleSize");
        end

        function probabilityZeroErrors(testCase)
            testCase.verifyError(@() bel_itu_p2109_rev1(1000, 0), "MATLAB:validators:mustBeGreaterThan");
        end

        function probabilityOneErrors(testCase)
            testCase.verifyError(@() bel_itu_p2109_rev1(1000, 1), "MATLAB:validators:mustBeLessThan");
        end

        function elevationOutOfRangeErrors(testCase)
            testCase.verifyError(@() bel_itu_p2109_rev1(1000, 0.5, 91), "MATLAB:validators:mustBeInRange");
        end

        function unknownTypeErrors(testCase)
            testCase.verifyError(@() bel_itu_p2109_rev1(1000, 0.5, 0, "brick"), "MATLAB:validators:mustBeMember");
        end
    end
end
