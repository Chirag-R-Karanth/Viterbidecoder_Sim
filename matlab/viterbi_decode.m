function payload = viterbi_decode(received)
% Hard-decision Viterbi decoder for terminated rate-1/2 [7 5] frames.
% Input is an interleaved column or row vector in generator order.
assert(isvector(received) && numel(received) >= 4 && ...
    mod(numel(received),2) == 0 && ...
    all(received(:) == 0 | received(:) == 1), ...
    'Expected a binary vector with two bits per trellis step.');
steps = numel(received)/2;
metrics = [0; Inf; Inf; Inf];
survivors = false(4,steps);
for k = 1:steps
    next = zeros(4,1);
    for state = 0:3
        input = floor(state/2);
        recent = mod(state,2);
        expected7 = mod(input + recent,2);
        expected5 = input;
        previous = 2*recent + 1;
        low = metrics(previous) + double(received(2*k-1) ~= expected7) ...
            + double(received(2*k) ~= expected5);
        high = metrics(previous+1) + double(received(2*k-1) == expected7) ...
            + double(received(2*k) == expected5);
        % Prefer the lower predecessor when the path metrics tie.
        survivors(state+1,k) = high < low;
        next(state+1) = min(low,high);
    end
    metrics = next;
end
payload = false(steps-2,1);
state = 0;
for k = steps:-1:1
    if k <= steps-2
        payload(k) = state >= 2;
    end
    state = 2*mod(state,2) + double(survivors(state+1,k));
end
end
