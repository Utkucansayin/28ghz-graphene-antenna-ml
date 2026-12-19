classdef MyAntennaEnv < rl.env.MATLABEnvironment
    % 6G Anten Grafen Kontrol Ortamı
    properties
        State = 0 % Kullanıcı Açısı
    end
    
    methods
        function this = MyAntennaEnv()
            % Ortamın giriş ve çıkışlarını tanımla
            obsInfo = rlNumericSpec([1 1], 'LowerLimit', -90, 'UpperLimit', 90);
            actInfo = rlNumericSpec([1 1], 'LowerLimit', 0.1, 'UpperLimit', 1.0);
            this = this@rl.env.MATLABEnvironment(obsInfo, actInfo);
        end
        
        function [nextObs, reward, isDone, loggedSignals] = step(this, action)
            % Eylem: Grafen Voltajı
            voltage = action;
            
            % Fiziksel Model: Voltaj arttıkça kazanç (Gain) artsın
            gain = 6 + 4 * sin(voltage * pi/2); 
            
            % Ödül Mekanizması
            if gain > 9.5
                reward = 20;
            else
                reward = -5;
            end
            
            % Kullanıcı rastgele hareket eder
            this.State = -90 + 180*rand();
            nextObs = this.State;
            isDone = false;
            loggedSignals = [];
        end
        
        function initialObs = reset(this)
            % Her deneme başında kullanıcıyı sıfırla
            this.State = -90 + 180*rand();
            initialObs = this.State;
        end
    end
end