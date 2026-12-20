function smoke_test()
%SMOKE_TEST  Exercise all eleven problems and the public PlatEMO interface.
    here = fileparts(mfilename('fullpath'));
    addpath(genpath(here));
    previous = rng;
    cleanup = onCleanup(@() rng(previous));
    rng(42,'twister');
    names = {'LTD1','LTD2','LTD3','LTD4','LTD5', ...
             'LTDSC0','LTDSC1','LTDSC2','LTDSC3','LTDSC4','LTDSC5'};
    for i = 1:numel(names)
        M = 2 + strcmp(names{i},'LTD5');
        [X,F,C] = platemo('algorithm',{@SF_LTDMOEA,3,0.1}, ...
            'problem',{str2func(names{i}),2,5,9},'N',25,'M',M,'D',6);
        assert(isequal(size(X),[125,6]) && isequal(size(F),[125,M]));
        assert(all(isfinite(F(:))) && all(C(:)==0));
        problem = feval(names{i},'N',25,'D',6,'parameter',{2,5,0,9});
        for e = 0:4
            idx = e*25+(1:25);
            problem.FE = e*25*2;
            expected = problem.CalObj(X(idx,:));
            assert(max(abs(F(idx,:)-expected),[],'all') < 1e-10);
        end
        fprintf('%s passed\n',names{i});
    end
    [X,F] = platemo('problem','LTD-SC0','N',20,'K',4,'alph',0.2, ...
        'taut',2,'nt',10,'maxIter',7);
    assert(isequal(size(X),[80,10]) && isequal(size(F),[80,2]));
    disp('All smoke tests passed.');
end
