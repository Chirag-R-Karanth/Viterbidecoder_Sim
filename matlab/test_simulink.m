function test_simulink()
model = build_viterbi_model();
out = sim(model);
expected = logical([1;0;1;1;0;0;1;0;0;1;1;0;1;0;0;1]);
assert(isequal(logical(out.decoded_payload.Data(:)),expected));
fprintf('Simulink recovered the payload after one coded bit flip.\n');
end
