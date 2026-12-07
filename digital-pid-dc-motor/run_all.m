%% Run all DC motor digital-control project tasks
% Run this script from any folder. Each task saves its plots and CSV tables
% beside the MATLAB files.

clear;
clc;
close all;

fprintf('Running Task 1...\n');
run(fullfile(fileparts(mfilename('fullpath')), 'Task_1.m'));

fprintf('Running Task 2...\n');
run(fullfile(fileparts(mfilename('fullpath')), 'Task_2.m'));

fprintf('Running Task 3...\n');
run(fullfile(fileparts(mfilename('fullpath')), 'Task_3.m'));

fprintf('\nAll tasks completed. See the plots folder and CSV result files.\n');
