import { pageTitle } from 'ember-page-title';
import { LinkTo } from '@ember/routing';
import SiteDomainBadge from 'daybreak/components/site-domain-badge';

<template>
  {{pageTitle "Daybreak"}}

  <div class="shell">
    <header class="site-header">
      <LinkTo @route="index" class="site-header__mark">
        <svg
          width="22"
          height="22"
          viewBox="0 0 24 24"
          fill="none"
          aria-hidden="true"
        >
          <circle cx="12" cy="15" r="5" fill="#3987e5" />
          <rect x="2" y="19" width="20" height="2" rx="1" fill="#c3c2b7" />
          <path
            d="M12 4v3M5.6 7.6l2.1 2.1M18.4 7.6l-2.1 2.1"
            stroke="#c98500"
            stroke-width="2"
            stroke-linecap="round"
          />
        </svg>
        Daybreak
      </LinkTo>
      <SiteDomainBadge />
    </header>

    <main>
      {{outlet}}
    </main>

    <footer class="site-footer">
      Daybreak is a demo rank-tracking and AI-visibility dashboard built in
      Ember by Andrew Urom for a Nightwatch application.
      <a
        href="https://github.com/Akius1/daybreak"
        target="_blank"
        rel="noopener noreferrer"
      >Source on GitHub</a>
    </footer>
  </div>
</template>
