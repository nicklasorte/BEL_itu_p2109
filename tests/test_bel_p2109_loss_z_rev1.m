classdef test_bel_p2109_loss_z_rev1 < matlab.unittest.TestCase
    %TEST_BEL_P2109_LOSS_Z_REV1 Unit tests for bel_p2109_loss_z_rev1.
    %   Run with: runtests('test_bel_p2109_loss_z_rev1')
    %
    %   Known values were computed independently in Python from Eq. 1 to 10
    %   of Rec. ITU-R P.2109-2.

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
        function zeroZIsMedian(testCase)
            testCase.verifyEqual(bel_p2109_loss_z_rev1(1000, 0, 0, "traditional"), 14.312813341405839, "AbsTol", 1e-9);
        end

        function oneSigma(testCase)
            testCase.verifyEqual(bel_p2109_loss_z_rev1(1000, 1, 0, "traditional"), 22.80815372578331, "AbsTol", 1e-9);
        end

        function slopeMatchesKnownValue(testCase)
            [loss_db, terms] = bel_p2109_loss_z_rev1(3500, 0.5, 10, "thermally_efficient");
            testCase.verifyEqual(loss_db, 39.53098933378405, "AbsTol", 1e-9);
            testCase.verifyEqual(terms.dloss_dz, 14.683689093751255, "AbsTol", 1e-9);
        end

        function slopeMatchesCentralDifference(testCase, building_type)
            % Independent check: a central difference of the loss itself.
            f_mhz = [500 3500 28000];
            z = (-2:1:2).';
            h = 1e-5;
            [~, terms] = bel_p2109_loss_z_rev1(f_mhz, z, 10, building_type);
            up = bel_p2109_loss_z_rev1(f_mhz, z + h, 10, building_type);
            down = bel_p2109_loss_z_rev1(f_mhz, z - h, 10, building_type);
            testCase.verifyEqual(terms.dloss_dz, (up - down) ./ (2 * h), "RelTol", 1e-6);
        end

        function lossIncreasesWithZ(testCase, building_type)
            % Invariant: sigma1 and sigma2 are positive, so the slope is positive.
            f_mhz = min(max(logspace(log10(80), 5, 40), 80), 100000);
            z = linspace(-5, 5, 101).';
            [loss_db, terms] = bel_p2109_loss_z_rev1(f_mhz, z, 0, building_type);
            testCase.verifyGreaterThan(diff(loss_db, 1, 1), 0);
            testCase.verifyGreaterThan(terms.dloss_dz, 0);
        end

        function sumBoundedByLargestTerm(testCase, building_type)
            % Invariant: max(A,B,C) <= loss <= max(A,B,C) + 10*log10(3).
            f_mhz = min(max(logspace(log10(80), 5, 50), 80), 100000);
            z = [-2.3263; 0; 2.3263];
            [loss_db, terms] = bel_p2109_loss_z_rev1(f_mhz, z, 20, building_type);
            largest = max(max(terms.a_db, terms.b_db), terms.c_db);
            testCase.verifyGreaterThanOrEqual(loss_db, largest - 1e-9);
            testCase.verifyLessThanOrEqual(loss_db, largest + 10 * log10(3) + 1e-9);
        end

        function outputShapes(testCase)
            [loss_db, terms] = bel_p2109_loss_z_rev1([1000 2000 3000], [-1; 0; 1; 2], 0, "traditional");
            testCase.verifySize(loss_db, [4 3]);
            testCase.verifySize(terms.sigma1, [1 3]);
            testCase.verifySize(terms.dloss_dz, [4 3]);
            testCase.verifyClass(loss_db, "double");
        end

        function singleOutputCall(testCase)
            loss_db = bel_p2109_loss_z_rev1(2000, 0.3);
            testCase.verifySize(loss_db, [1 1]);
        end

        function defaultsAreHorizontalTraditional(testCase)
            testCase.verifyEqual(bel_p2109_loss_z_rev1(2000, 0.3), ...
                bel_p2109_loss_z_rev1(2000, 0.3, 0, "traditional"), "AbsTol", 1e-12);
        end

        function hugeNegativeZApproachesFloor(testCase)
            % Physics: with z very negative, A and B vanish and loss tends to C = -3 dB.
            loss_db = bel_p2109_loss_z_rev1(1000, -60, 0, "traditional");
            testCase.verifyEqual(loss_db, -3.0, "AbsTol", 1e-6);
        end

        function unknownTypeFailsLoudly(testCase)
            testCase.verifyError(@() bel_p2109_loss_z_rev1(1000, 0, 0, "brick"), "MATLAB:validators:mustBeMember");
        end
    end
end
