bool shouldShowInitialShimmer({
  required bool isLoading,
  required bool hasCachedContent,
}) => isLoading && !hasCachedContent;
