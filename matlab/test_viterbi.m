function test_viterbi()
% Run in MATLAB or Octave. Exhaustively test all single-bit errors on short frames.
assert(isequal(conv_encode([1 0 1]),logical([1;1;1;0;0;0;1;0;1;1])));
for word = 0:255
    payload = logical(mod(floor(word ./ 2.^(0:7)),2).');
    coded = conv_encode(payload);
    assert(isequal(viterbi_decode(coded),payload));
    for index = 1:numel(coded)
        received = coded;
        received(index) = ~received(index);
        assert(isequal(viterbi_decode(received),payload));
    end
end
fprintf('MATLAB decoder passed 5376 clean and single-bit-error cases.\n');
end
