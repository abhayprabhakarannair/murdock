# Installs murdock from GitHub's registry. The installer still asks for
# disk, user and timezone.
ostreecontainer --url=ghcr.io/abhayprabhakarannair/murdock:latest --transport=registry --no-signature-verification

# Switch to the signed image right away, so no extra step after first boot.
%post --erroronfail
bootc switch --mutate-in-place --enforce-container-sigpolicy --transport registry ghcr.io/abhayprabhakarannair/murdock:latest
%end
