function [NextObs, Reward, IsDone, Log] = myStepFunction(Action, ~)
    Voltage = Action;
    % Basit Kazanç Modeli
    CurrentGain = 6 + 4 * sin(Voltage * pi/2); 

    if CurrentGain > 9.5
        Reward = 20;
    else
        Reward = -5;
    end

    NextObs = -90 + 180*rand();
    IsDone = false;
    Log = [];
end