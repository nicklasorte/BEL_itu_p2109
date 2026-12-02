function [mu1, sigma1, mu2, sigma2] = bel_p2109_mu_sigma_rev1(f_mhz, theta_deg, building_type)
%BEL_P2109_MU_SIGMA_REV1 Mean and standard deviation terms of Rec. ITU-R P.2109.
%   [mu1, sigma1, mu2, sigma2] = BEL_P2109_MU_SIGMA_REV1(f_mhz, theta_deg, building_type)
%
%   Inputs
%     f_mhz          Frequency in MHz. Positive and finite. The range of the
%                    Recommendation (80 MHz to 100 GHz) is not enforced here.
%     theta_deg      Elevation angle of the path at the building facade in
%                    degrees above the horizontal. Only |theta_deg| is used.
%     building_type  "traditional" or "thermally_efficient".
%
%   Outputs, in dB (Eqs. 5 to 10 of Rec. ITU-R P.2109-2, with f in GHz):
%     mu1    = L_h + L_e, with L_h = r + s*log10(f) + t*log10(f)^2
%              and L_e = 0.212*|theta|
%     sigma1 = u + v*log10(f)
%     mu2    = w + x*log10(f)
%     sigma2 = y + z*log10(f)
%
%   f_mhz and theta_deg combine by implicit expansion. Only mu1 depends on
%   theta_deg, so mu1 has the expanded size and the other outputs have the
%   size of f_mhz.

arguments
    f_mhz {mustBeNumeric, mustBeReal, mustBeFinite, mustBePositive}
    theta_deg {mustBeNumeric, mustBeReal, mustBeFinite}
    building_type (1,1) string {mustBeMember(building_type, ["traditional", "thermally_efficient"])}
end

c = bel_p2109_coefficients_rev1(building_type);

log_f = log10(f_mhz ./ 1000);   % The Recommendation's equations take f in GHz.
l_h = c.r + c.s .* log_f + c.t .* log_f .^ 2;
l_e = 0.212 .* abs(theta_deg);

mu1 = l_h + l_e;
sigma1 = c.u + c.v .* log_f;
mu2 = c.w + c.x .* log_f;
sigma2 = c.y + c.z .* log_f;
end
