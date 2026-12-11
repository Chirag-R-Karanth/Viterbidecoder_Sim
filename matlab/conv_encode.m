function coded = conv_encode(payload)
% Rate 1/2, K=3, generators [7 5] in octal. Append two zero tail bits.
assert(isvector(payload) && all(payload(:) == 0 | payload(:) == 1), ...
    'Payload must be a binary vector.');
bits = [logical(payload(:)); false(2,1)];
coded = false(2*numel(bits),1);
recent = false;
older = false;
for k = 1:numel(bits)
    bit = bits(k);
    coded(2*k-1) = xor(xor(bit,recent),older);
    coded(2*k) = xor(bit,older);
    older = recent;
    recent = bit;
end
end
