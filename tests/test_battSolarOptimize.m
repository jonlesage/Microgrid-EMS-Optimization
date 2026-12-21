function tests = test_battSolarOptimize
tests = functiontests(localfunctions);
end

function testDischargeAtMinimumEnergy(testCase)
limits = struct('Emin',2,'Emax',8,'Pmin',-4,'Pmax',4);
for horizon = [1 3]
    [Pgrid,Pbatt,Ebatt] = runOptimizer('Resources',horizon,1,...
        zeros(horizon,1),ones(horizon,1),2,ones(horizon,1),0,limits);
    verifyEnergyBalance(testCase,Pgrid,Pbatt,Ebatt,2,1,limits);
    verifyEqual(testCase,sum(Pbatt),0,'AbsTol',1e-8);
end
end

function testChargeAtMaximumEnergy(testCase)
limits = struct('Emin',2,'Emax',8,'Pmin',-4,'Pmax',4);
[Pgrid,Pbatt,Ebatt] = runOptimizer('Resources',3,1,...
    zeros(3,1),ones(3,1),8,-ones(3,1),0,limits);
verifyEnergyBalance(testCase,Pgrid,Pbatt,Ebatt,8,1,limits);
verifyEqual(testCase,sum(Pbatt),0,'AbsTol',1e-8);
end

function testRewardUsesFinalEnergy(testCase)
limits = struct('Emin',2,'Emax',8,'Pmin',-4,'Pmax',4);
[Pgrid,Pbatt,Ebatt] = runOptimizer('Resources',1,1,0,1,5,1,2,limits);
verifyEnergyBalance(testCase,Pgrid,Pbatt,Ebatt,5,1,limits);
verifyEqual(testCase,Pbatt,-3,'AbsTol',1e-8);
end

function testImplementationsAgree(testCase)
limits = struct('Emin',2,'Emax',8,'Pmin',-4,'Pmax',4);
N = 4;
dt = 0.5;
pv = [0;2;0;1];
loadPower = ones(N,1);
prices = [3;1;4;2];
weight = 0.7;
folders = {'Resources','EMS_Optimization_MATLAB_Only'};
objectives = zeros(1,3);
for i = 1:3
    if i < 3
        folder = folders{i};
        name = 'battSolarOptimize';
    else
        folder = folders{2};
        name = 'battSolarOptimize_fullMatrices';
    end
    [Pgrid,Pbatt,Ebatt] = runOptimizer(folder,N,dt,pv,loadPower,...
        5,prices,weight,limits,name);
    verifyEnergyBalance(testCase,Pgrid,Pbatt,Ebatt,5,dt,limits,pv,loadPower);
    objectives(i) = dt*prices'*Pgrid - weight*(Ebatt(end)-dt*Pbatt(end));
end
verifyEqual(testCase,objectives,objectives(1)*ones(1,3),'AbsTol',1e-8);
end

function [Pgrid,Pbatt,Ebatt] = runOptimizer(folder,varargin)
name = 'battSolarOptimize';
if ischar(varargin{end})
    name = varargin{end};
    varargin(end) = [];
end
root = fileparts(fileparts(mfilename('fullpath')));
oldPath = path;
cleanup = onCleanup(@() path(oldPath));
addpath(fullfile(root,folder),'-begin');
clear battSolarOptimize battSolarOptimize_fullMatrices
[Pgrid,Pbatt,Ebatt] = feval(name,varargin{:});
end

function verifyEnergyBalance(testCase,Pgrid,Pbatt,Ebatt,Einit,dt,limits,pv,loadPower)
if nargin < 9
    pv = zeros(size(Pbatt));
    loadPower = ones(size(Pbatt));
end
physicalEnergy = [Einit;Einit-dt*cumsum(Pbatt)];
verifySize(testCase,Ebatt,size(Pbatt));
verifyEqual(testCase,Ebatt,physicalEnergy(1:end-1),'AbsTol',1e-8);
verifyGreaterThanOrEqual(testCase,physicalEnergy,limits.Emin-1e-8);
verifyLessThanOrEqual(testCase,physicalEnergy,limits.Emax+1e-8);
verifyEqual(testCase,pv+Pgrid+Pbatt,loadPower,'AbsTol',1e-8);
end
