function [K,alph] = validateLTDSettings(obj,K,alph)
    M = 2 + isa(obj,'LTD5');
% Each spatial carrier has a fixed number of objectives.
    validateattributes(obj.M,{'numeric'},{'scalar','real','finite','integer'},class(obj),'M');
    assert(obj.M == M,'%s has exactly %d objectives. Set M to %d.',class(obj),M,M);
    validateattributes(obj.N,{'numeric'},{'scalar','real','finite','integer','>',M},class(obj),'N');
    validateattributes(obj.D,{'numeric'},{'scalar','real','finite','integer','>=',M},class(obj),'D');
    validateattributes(obj.taut,{'numeric'},{'scalar','real','finite','integer','positive'},class(obj),'taut');
    validateattributes(obj.nt,{'numeric'},{'scalar','real','finite','positive'},class(obj),'nt');
    validateattributes(obj.maxIter,{'numeric'},{'scalar','real','finite','integer','positive'},class(obj),'maxIter');
    assert(obj.starIter == 0,'This version of SF-LTDMOEA starts at generation 0.');
    if isempty(K); K = 7; end
    if isempty(alph); alph = 0.09; end
    validateattributes(K,{'numeric'},{'real','scalar','finite','integer','positive','<=',obj.N},'SF_LTDMOEA','K');
    validateattributes(alph,{'numeric'},{'real','scalar','finite','>=',0,'<=',1},'SF_LTDMOEA','alph');
    assert(K*round(alph*obj.N)+round(0.2*obj.N) <= obj.N, ...
        'Reduce K or alph. K * round(alph * N) + round(0.2 * N) must be at most N.');
end
