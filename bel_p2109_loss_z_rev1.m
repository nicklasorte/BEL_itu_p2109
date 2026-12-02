function [loss_db, terms] = bel_p2109_loss_z_rev1(f_mhz, z, theta_deg, building_type)
%BEL_P2109_LOSS_Z_REV1 Vectorized building entry loss as a function of z.
%   [loss_db, terms] = BEL_P2109_LOSS_Z_REV1(f_mhz, z, theta_deg, building_type)
%
%   Core of the P.2109 model (Eq. 1 to 10 of Rec. ITU-R P.2109-2). The
%   normal quantile z = F^-1(P) is an input, so a caller can pass any z grid
%   or random normal draws without a second pass through the quantile
%   function. Base MATLAB only: no toolbox is required.
%
%   Unlike bel_itu_p2109_rev1, this function accepts a vector of frequencies
%   in MHz and does not check the range of the Recommendation (80 MHz to
%   100 GHz). Inputs combine by implicit expansion. For example, a 1-by-N
%   f_mhz and an M-by-1 z return an M-by-N result.
%
%   Outputs
%     loss_db  Building entry loss in dB.
%     terms    Struct, built only when requested, with a_db, b_db, c_db,
%              sigma1, sigma2, and dloss_dz (the slope of loss_db with
%              respect to z, in dB per unit z, which is always positive).

arguments
    f_mhz {mustBeNumeric}
    z {mustBeNumeric}
    theta_deg {mustBeNumeric} = 0
    building_type (1,1) string = "traditional"
end

[mu1, sigma1, mu2, sigma2] = bel_p2109_mu_sigma_rev1(f_mhz, theta_deg, building_type);

a_db = z .* sigma1 + mu1;
b_db = z .* sigma2 + mu2;
c_db = -3.0;

% Sum the three terms in linear power. exp(k*x) with k = ln(10)/10 is 10^(x/10).
% Considered: db2pow and pow2db (Signal Processing Toolbox). They add a license
% dependency and input checks that cost time on large arrays.
k = log(10) / 10;
w_a = exp(k .* a_db);
w_b = exp(k .* b_db);
w_c = exp(k * c_db);
w_sum = w_a + w_b + w_c;
loss_db = 10 .* log10(w_sum);

if nargout > 1
    % d(loss)/dz = (w_a*sigma1 + w_b*sigma2) / w_sum, from the chain rule.
    terms = struct('a_db', a_db, 'b_db', b_db, 'c_db', c_db, ...
        'sigma1', sigma1, 'sigma2', sigma2, ...
        'dloss_dz', (w_a .* sigma1 + w_b .* sigma2) ./ w_sum);
end
end
