import KeywordDetail from 'daybreak/components/keyword-detail';

<template>
  {{#if @model}}
    <KeywordDetail @keywordId={{@model}} />
  {{/if}}
</template>
