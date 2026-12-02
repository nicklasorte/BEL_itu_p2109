% BENCHMARK_BEL_P2109_REV1 Time bel_itu_p2109_rev1 against a toolbox reference.
%   Compares the vectorized base-MATLAB implementation with a version built
%   from norminv, pow2db, and db2pow on a 1000-by-1000 grid of probability
%   and elevation angle at 3500 MHz, and reports the largest difference.
%   Run it from the repo folder: benchmark_bel_p2109_rev1

f_mhz = 3500;
p = linspace(0.01, 0.99, 1000).';       % 1000-by-1
theta_deg = linspace(0, 90, 1000);      % 1-by-1000
building_type = "traditional";

t_new = timeit(@() bel_itu_p2109_rev1(f_mhz, p, theta_deg, building_type));
t_ref = timeit(@() reference_loss(f_mhz, p, theta_deg, building_type));
max_diff_db = max(abs(bel_itu_p2109_rev1(f_mhz, p, theta_deg, building_type) ...
    - reference_loss(f_mhz, p, theta_deg, building_type)), [], "all");

fprintf("vectorized, base MATLAB: %.4f s\n", t_new);
fprintf("toolbox reference:       %.4f s\n", t_ref);
fprintf("speedup: %.2f times, max difference: %.2e dB\n", t_ref / t_new, max_diff_db);

function loss_db = reference_loss(f_mhz, p, theta_deg, building_type)
[mu1, sigma1, mu2, sigma2] = bel_p2109_mu_sigma_rev1(f_mhz, theta_deg, building_type);
z = norminv(p);
loss_db = pow2db(db2pow(z .* sigma1 + mu1) + db2pow(z .* sigma2 + mu2) + db2pow(-3.0));
end
