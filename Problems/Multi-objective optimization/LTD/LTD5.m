classdef LTD5 < PROBLEM
% <multi> <real> <large/none> <dynamic>
% taut    --- 10   --- Generations per environment
% nt      --- 10   --- Time scaling factor
% starIter--- 0    --- First generation represented in reference sets
% maxIter --- 1000 --- Maximum number of generations
% LTD5: regime switching on the parity-corrected DF12 spatial carrier.
% t1 controls PS motion and t2 controls PF-hole motion independently.

    properties
        taut;
        nt;
        Optimums;
        starIter;
        maxIter;
        K;
        alph;
        name = 'LTD5';
    end
    methods
        function Setting(obj)
            [obj.taut,obj.nt,obj.starIter,obj.maxIter,obj.K,obj.alph] = ...
                obj.ParameterSet(10,10,0,1000,7,0.05);
            obj.maxFE = obj.N*obj.maxIter;
            obj.M = 3;
            if isempty(obj.D); obj.D = obj.M+9; end
            obj.lower = [0,0,-ones(1,obj.D-2)];
            obj.upper = [1,1, ones(1,obj.D-2)];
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
            regimeTime = LTDDynamicFactor('LTD5',t,environmentIndex);
            t1 = regimeTime(1);
            t2 = regimeTime(2);

            k = floor(10*sin(pi*t2));
            r = 1-mod(k,2);
            target = sin(t1.*PopDec(:,1));
            distance = sum((PopDec(:,3:end)-target).^2,2);
            phase = floor(k*(2*PopDec(:,1:2)-r));
            hole = abs(prod(sin(pi/2*phase),2));
            g = 1+distance+hole;

            PopObj(:,1) = g.*cos(0.5*pi*PopDec(:,1)).* ...
                cos(0.5*pi*PopDec(:,2));
            PopObj(:,2) = g.*cos(0.5*pi*PopDec(:,1)).* ...
                sin(0.5*pi*PopDec(:,2));
            PopObj(:,3) = g.*sin(0.5*pi*PopDec(:,1));
        end

        function R = GetOptimum(obj,N)
            firstEnvironment = floor(obj.starIter/obj.taut);
            lastEnvironment = floor((obj.maxIter-1)/obj.taut);
            environmentIndex = (firstEnvironment:lastEnvironment)';
            t = environmentIndex/obj.nt;
            regimeTime = LTDDynamicFactor('LTD5',t,environmentIndex);
            t2 = regimeTime(:,2);

            nSide = ceil(sqrt(4*N));
            [X1,X2] = meshgrid(linspace(0,1,nSide));
            X = [X1(:),X2(:)];
            obj.Optimums = cell(length(t),2);
            pfCache = cell(21,1);
            for i = 1:length(t)
                k = floor(10*sin(pi*t2(i)));
                cacheIndex = k+11;
                if isempty(pfCache{cacheIndex})
                    r = 1-mod(k,2);
                    phase = floor(k*(2*X-r));
                    hole = abs(prod(sin(pi/2*phase),2));
                    valid = hole < 1e-10;
                    x1 = X1(valid);
                    x2 = X2(valid);
                    PF = [cos(0.5*pi*x1).*cos(0.5*pi*x2), ...
                          cos(0.5*pi*x1).*sin(0.5*pi*x2), ...
                          sin(0.5*pi*x1)];
                    if size(PF,1) > N
                        index = round(linspace(1,size(PF,1),N));
                        PF = PF(index,:);
                    end
                    pfCache{cacheIndex} = PF;
                end
                obj.Optimums(i,:) = {environmentIndex(i),pfCache{cacheIndex}};
            end
            R = cat(1,obj.Optimums{:,2});
        end

        function R = GetPF(~)
            a = linspace(0,pi/2,10)';
            R = {sin(a)*cos(a'),sin(a)*sin(a'),cos(a)*ones(size(a'))};
        end

        function score = CalMetric(obj,metName,Population)
            environmentIndex = floor(Population.adds/obj.N/obj.taut);
            [change,allEnvironment] = metricState(obj,environmentIndex);
            Scores = zeros(1,length(change)-1);
            for i = 1:length(Scores)
                subPop = Population(change(i)+1:change(i+1));
                index = find(environmentIndex(change(i)+1)==allEnvironment,1);
                Scores(i) = feval(metName,subPop,obj.Optimums{index,2});
            end
            score = mean(Scores);
        end

        function score = CalMetric2(obj,metName,Population)
            environmentIndex = floor(Population.adds/obj.N/obj.taut);
            [change,allEnvironment] = metricState(obj,environmentIndex);
            Scores = zeros(1,length(change)-1);
            for i = 1:length(Scores)
                subPop = Population(change(i)+1:change(i+1));
                index = find(environmentIndex(change(i)+1)==allEnvironment,1);
                Scores(i) = feval(metName,subPop,obj.Optimums{index,2});
            end
            score = mean(Scores);
            if length(Scores) > 1; score = Scores; end
        end

        function DrawObj(obj,Population)
            environmentIndex = floor(Population.adds/obj.N/obj.taut);
            [change,allEnvironment] = metricState(obj,environmentIndex);
            tempStream = RandStream('mlfg6331_64','Seed',2);
            for i = 1:length(change)-1
                color = rand(tempStream,1,3);
                index = find(environmentIndex(change(i)+1)==allEnvironment,1);
                currentPF = obj.Optimums{index,2};
                Draw(currentPF,'.','MarkerSize',4,'Color',color, ...
                    {'\it f\rm_1','\it f\rm_2','\it f\rm_3'});
                Draw(Population(change(i)+1:change(i+1)).objs, ...
                    'o','MarkerSize',6,'Markerfacecolor',sqrt(color), ...
                    'Markeredgecolor',color);
            end
        end
    end
end

function [change,allEnvironment] = metricState(obj,environmentIndex)
    environmentIndex = environmentIndex(:);
    change = [0;find(environmentIndex(1:end-1)~=environmentIndex(2:end)); ...
        length(environmentIndex)];
    allEnvironment = cell2mat(obj.Optimums(:,1));
end
