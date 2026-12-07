%% Task 1 - Sampled-data model of the DC motor
% MSE 481: Industrial Control Systems
% This script constructs the continuous-time motor model and converts it
% to a discrete-time model with a zero-order hold and Ts = 0.05 s.

clear;
clc;
close all;

projectRoot = fileparts(mfilename('fullpath'));
plotsDir = fullfile(projectRoot, 'plots');
if ~exist(plotsDir, 'dir')
    mkdir(plotsDir);
end

%% Motor parameters
J = 0.01;       % Rotor inertia (kg.m^2)
b = 0.1;        % Viscous friction coefficient (N.m.s)
K = 0.01;       % Motor torque and back-emf constant
R = 1;          % Armature resistance (ohm)
L = 0.5;        % Armature inductance (H)

%% Continuous-time transfer function
% G(s) = K / [(J*s+b)(L*s+R) + K^2]
numMotor = K;
denMotor = [J*L, J*R + b*L, b*R + K^2];
G_s = tf(numMotor, denMotor);

%% ZOH discretization
Ts = 0.05;
G_z = c2d(G_s, Ts, 'zoh');

fprintf('\nTASK 1 - SAMPLED-DATA MOTOR MODEL\n');
fprintf('=================================\n');
fprintf('Continuous-time plant G(s):\n');
display(G_s);
fprintf('Discrete-time plant G(z), Ts = %.3f s, ZOH:\n', Ts);
display(G_z);
fprintf('Continuous DC gain: %.9f\n', dcgain(G_s));
fprintf('Discrete DC gain:   %.9f\n', dcgain(G_z));
fprintf('Discrete poles:\n');
disp(pole(G_z));

%% Compare continuous and sampled open-loop responses
tContinuous = linspace(0, 5, 2001);
tDiscrete = 0:Ts:5;
[yContinuous, tContinuous] = step(G_s, tContinuous);
[yDiscrete, tDiscrete] = step(G_z, tDiscrete);
yContinuous = squeeze(yContinuous);
yDiscrete = squeeze(yDiscrete);

fig = figure('Color', 'w', 'Position', [100 100 1000 600]);
plot(tContinuous, yContinuous, 'LineWidth', 2.2, ...
    'Color', [0.00 0.35 0.70]);
hold on;
stairs(tDiscrete, yDiscrete, 'LineWidth', 1.8, ...
    'Color', [0.85 0.25 0.10]);
grid on;
xlabel('Time (s)');
ylabel('Motor speed (rad/s)');
title('Task 1: Continuous and ZOH Sampled DC Motor Models');
legend('Continuous model', 'Discrete model, T_s = 0.05 s', ...
    'Location', 'southeast');
set(gca, 'FontSize', 12, 'LineWidth', 1);

exportgraphics(fig, fullfile(plotsDir, ...
    '01_Task1_Plant_Model_Comparison.png'), 'Resolution', 300);

fprintf('Plot saved to: %s\n\n', fullfile(plotsDir, ...
    '01_Task1_Plant_Model_Comparison.png'));

