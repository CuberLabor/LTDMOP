classdef LTD2 < PROBLEM
% <multi> <real> <large/none> <dynamic>
% taut    --- 10   --- Generations per environment
% nt      --- 10   --- Time scaling factor
% starIter--- 0    --- First generation represented in reference sets
% maxIter --- 1000 --- Maximum number of generations
% LTD2: local regular accumulation plus probabilistic long-term resets.
% The DF2 carrier uses x1 permanently as the position variable.

    properties
        taut;
        nt;
        Optimums;
        starIter;
        maxIter;
        K;
        alph;
        name = 'LTD2';
    end
    methods
        function Setting(obj)
            [obj.taut,obj.nt,obj.starIter,obj.maxIter,obj.K,obj.alph] = ...
                obj.ParameterSet(10,10,0,1000,5,0.1);
            obj.maxFE = obj.N*obj.maxIter;
            obj.M = 2;
            if isempty(obj.D); obj.D = 10; end
            obj.lower = [0,zeros(1,obj.D-1)];
            obj.upper = [1,2*ones(1,obj.D-1)];
            obj.encoding = ones(1,obj.D);
        end

        function Population = Evaluation(obj,varargin)
            PopDec = obj.CalDec(varargin{1});
            PopObj = obj.CalObj(PopDec);
            PopCon = obj.CalCon(PopDec);
            Population = SOLUTION(PopDec,PopObj,PopCon, ...
                zeros(size(PopDec,1),1)+obj.FE);
            obj.FE = obj.FE+length(Population);
        end

        function PopObj = CalObj(obj,PopDec)
            environmentIndex = floor(obj.FE/obj.N/obj.taut);
            t = environmentIndex/obj.nt;
            G = LTDDynamicFactor('LTD2',t,environmentIndex);
            g = 1+sum((PopDec(:,2:end)-G).^2,2);
            PopObj(:,1) = PopDec(:,1);
            PopObj(:,2) = g.*(1-sqrt(PopObj(:,1)./g));
        end

        function R = GetOptimum(~,N)
            x = linspace(0,1,N)';
            R = [x,1-sqrt(x)];
        end

        function R = GetPF(obj)
            R = obj.GetOptimum(100);
        end

        function score = CalMetric(obj,metName,Population)
            environmentIndex = floor(Population.adds/obj.N/obj.taut);
            change = environmentChanges(environmentIndex);
            Scores = zeros(1,length(change)-1);
            for i = 1:length(Scores)
                subPop = Population(change(i)+1:change(i+1));
                Scores(i) = feval(metName,subPop,obj.optimum);
            end
            score = mean(Scores);
        end

        function score = CalMetric2(obj,metName,Population)
            environmentIndex = floor(Population.adds/obj.N/obj.taut);
            change = environmentChanges(environmentIndex);
            Scores = zeros(1,length(change)-1);
            for i = 1:length(Scores)
                subPop = Population(change(i)+1:change(i+1));
                Scores(i) = feval(metName,subPop,obj.optimum);
            end
            score = mean(Scores);
            if length(Scores) > 1; score = Scores; end
        end

        function DrawObj(obj,Population)
            environmentIndex = floor(Population.adds/obj.N/obj.taut);
            change = environmentChanges(environmentIndex);
            tempStream = RandStream('mlfg6331_64','Seed',2);
            for i = 1:length(change)-1
                color = rand(tempStream,1,3);
                offset = (i-1)*0.1;
                Draw(Population(change(i)+1:change(i+1)).objs+offset, ...
                    'o','MarkerSize',5,'Markerfacecolor',sqrt(color), ...
                    'Markeredgecolor',color,{'\it f\rm_1','\it f\rm_2',[]});
                Draw(obj.PF+offset,'-','LineWidth',1,'Color',color);
            end
        end
    end
end

function change = environmentChanges(environmentIndex)
    environmentIndex = environmentIndex(:);
    change = [0;find(environmentIndex(1:end-1)~=environmentIndex(2:end)); ...
        length(environmentIndex)];
end
