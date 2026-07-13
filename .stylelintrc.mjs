export default {
  extends: ['stylelint-config-standard'],
  rules: {
    // Class names follow BEM (block__element--modifier).
    'selector-class-pattern': [
      '^[a-z]([a-z0-9-]+)?(__[a-z0-9-]+)?(--[a-z0-9-]+)?$',
      { resolveNestedSelectors: true },
    ],
  },
};
