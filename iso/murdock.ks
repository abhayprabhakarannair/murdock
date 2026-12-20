ostreecontainer --url=ghcr.io/abhayprabhakarannair/murdock:latest --transport=registry --no-signature-verification

%post --erroronfail
bootc switch --mutate-in-place --enforce-container-sigpolicy --transport registry ghcr.io/abhayprabhakarannair/murdock:latest
%end
