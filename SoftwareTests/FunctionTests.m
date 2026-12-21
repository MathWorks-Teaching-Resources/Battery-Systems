classdef FunctionTests < matlab.unittest.TestCase

    % https://www.mathworks.com/help/matlab/matlab_prog/use-parameters-in-class-based-tests.html

    properties (TestParameter)
        FinalTime = {0.005, 0.015, 0.02};
    end

    methods (TestMethodSetup)
        function setUpScenarioEnvironment(testCase)
            rootFolder = fileparts(fileparts(mfilename("fullpath")));
            testCase.applyFixture(matlab.unittest.fixtures.CurrentFolderFixture(rootFolder));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture( ...
                fullfile(rootFolder, "FunctionLibrary")));
        end
    end

    methods(Test)    

        function scenarioIncludesFinalTime(testCase, FinalTime)
            initialSoC = 0.7;
            dischargeCurrent = 1;
            [time, current, voltage, soc] = CreateScenario( ...
                FinalTime=FinalTime, SampleTime=FinalTime, SoC0=initialSoC, ...
                Type="Continuous Discharge", MaxCurrent=dischargeCurrent, ...
                AddNoise=false);

            data = load(fullfile("Data", "LiIonCell.mat"), "LiIon");
            expectedSoC = initialSoC - dischargeCurrent*time/(3600*data.LiIon.Capacity);
            testCase.verifyEqual(time, [0 FinalTime]);
            testCase.verifyEqual(current, dischargeCurrent*ones(size(time)));
            testCase.verifyEqual(soc, expectedSoC, AbsTol=1e-12);
            testCase.verifyTrue(all(isfinite(voltage)));
        end

    end % methods

end % classdef