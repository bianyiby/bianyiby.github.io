---
permalink: /
title: ""
excerpt: ""
author_profile: true
redirect_from:
  - /about/
  - /about.html
---

{% for section in site.data.navigation.main %}
{% if section.component %}
{% unless section.component == 'about' %}
<h2 id="{{ section.url | split: '#' | last | escape }}"{% if section.component == 'students' %} style="margin-bottom: 0;"{% endif %}>{{ section.icon }} {{ section.heading | default: section.title | escape }}</h2>
{% endunless %}
{% include sections/{{ section.component }}.html %}
{% endif %}
{% endfor %}

{% include sections/publications.html %}
