classdef test_bel_p2109_mu_sigma_rev1 < matlab.unittest.TestCase
    %TEST_BEL_P2109_MU_SIGMA_REV1 Unit tests for bel_p2109_mu_sigma_rev1.
    %   Run with: runtests('test_bel_p2109_mu_sigma_rev1')
    %
    %   Expected values come from a hand evaluation of Eqs. 5 to 10 of
    %   Rec. ITU-R P.2109-2 with the Table 1 coefficients (checked in Python).

    properties (TestParameter)
        building_type = struct("traditional", "traditional", "thermally_efficient", "thermally_efficient")
    end

    methods (TestClassSetup)
        function addRepoToPath(testCase)
            repo_dir = fileparts(fileparts(mfilename("fullpath")));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(repo_dir));
        end
    end

    methods (Test)
        function oneGhzTraditional(testCase)
            % At 1000 MHz (1 GHz) log10(f) = 0, so each output is its constant term.
            [mu1, sigma1, mu2, sigma2] = bel_p2109_mu_sigma_rev1(1000, 0, "traditional");
            testCase.verifyEqual([mu1 sigma1 mu2 sigma2], [12.64 9.6 9.1 4.5], "AbsTol", 1e-12);
        end

        function tenGhzTraditional(testCase)
            % At 10000 MHz (10 GHz) log10(f) = 1, so mu1 = 12.64 + 3.72 + 0.96.
            [mu1, sigma1, mu2, sigma2] = bel_p2109_mu_sigma_rev1(10000, 0, "traditional");
            testCase.verifyEqual([mu1 sigma1 mu2 sigma2], [17.32 11.6 6.1 2.5], "AbsTol", 1e-12);
        end

        function tenGhzThermallyEfficient(testCase)
            [mu1, sigma1, mu2, sigma2] = bel_p2109_mu_sigma_rev1(10000, 0, "thermally_efficient");
            testCase.verifyEqual([mu1 sigma1 mu2 sigma2], [33.67 17.3 24.9 7.3], "AbsTol", 1e-12);
        end

        function elevationAddsToMu1Only(testCase)
            % L_e = 0.212*30 = 6.36 dB at 30 degrees; the other terms don't move.
            [mu1_0, s1_0, mu2_0, s2_0] = bel_p2109_mu_sigma_rev1(1000, 0, "traditional");
            [mu1_30, s1_30, mu2_30, s2_30] = bel_p2109_mu_sigma_rev1(1000, 30, "traditional");
            testCase.verifyEqual(mu1_30 - mu1_0, 6.36, "AbsTol", 1e-12);
            testCase.verifyEqual([s1_30 mu2_30 s2_30], [s1_0 mu2_0 s2_0], "AbsTol", 1e-12);
        end

        function elevationSignDoesNotMatter(testCase, building_type)
            % Invariant: only |theta| enters.
            mu1_pos = bel_p2109_mu_sigma_rev1(3500, 30, building_type);
            mu1_neg = bel_p2109_mu_sigma_rev1(3500, -30, building_type);
            testCase.verifyEqual(mu1_neg, mu1_pos, "AbsTol", 1e-12);
        end

        function sigmasStayPositiveOverRecRange(testCase, building_type)
            % Physics: a standard deviation must be positive from 80 MHz to 100 GHz.
            f_mhz = min(max(logspace(log10(80), 5, 200), 80), 100000);
            [~, sigma1, ~, sigma2] = bel_p2109_mu_sigma_rev1(f_mhz, 0, building_type);
            testCase.verifyGreaterThan(sigma1, 0);
            testCase.verifyGreaterThan(sigma2, 0);
        end

        function broadcastShapes(testCase)
            % Output contract: mu1 expands over theta; the others follow f.
            f_mhz = [1000 2000 3000];
            theta_deg = [0; 10; 20; 30];
            [mu1, sigma1, mu2, sigma2] = bel_p2109_mu_sigma_rev1(f_mhz, theta_deg, "traditional");
            testCase.verifySize(mu1, [4 3]);
            testCase.verifySize(sigma1, [1 3]);
            testCase.verifySize(mu2, [1 3]);
            testCase.verifySize(sigma2, [1 3]);
        end

        function scalarOutputsAreDouble(testCase)
            [mu1, sigma1, mu2, sigma2] = bel_p2109_mu_sigma_rev1(2000, 5, "traditional");
            testCase.verifyClass(mu1, "double");
            testCase.verifySize(mu1, [1 1]);
            testCase.verifySize(sigma1, [1 1]);
            testCase.verifySize(mu2, [1 1]);
            testCase.verifySize(sigma2, [1 1]);
        end

        function negativeFrequencyErrors(testCase)
            testCase.verifyError(@() bel_p2109_mu_sigma_rev1(-1, 0, "traditional"), "MATLAB:validators:mustBePositive");
        end

        function zeroFrequencyErrors(testCase)
            testCase.verifyError(@() bel_p2109_mu_sigma_rev1(0, 0, "traditional"), "MATLAB:validators:mustBePositive");
        end

        function infiniteFrequencyErrors(testCase)
            testCase.verifyError(@() bel_p2109_mu_sigma_rev1(Inf, 0, "traditional"), "MATLAB:validators:mustBeFinite");
        end

        function unknownTypeErrors(testCase)
            testCase.verifyError(@() bel_p2109_mu_sigma_rev1(1000, 0, "brick"), "MATLAB:validators:mustBeMember");
        end
    end
end
