---
permalink: /publications/
title: Full Publications
icon: 📝
legend: "* represents corresponding author"
author_profile: true
---

<span class="anchor" id="publications"></span>

# {{ page.icon }} {{ page.title }}

<p class="publication-legend">{{ page.legend | escape }}</p>

<div class="pub-filters" id="pub-filters" role="group" aria-label="Filter publications" hidden></div>

<div class="publications publications-list">
{% bibliography --template bib_pub --group_by none %}
</div>

<nav class="pub-year-nav" id="pub-year-nav" aria-label="Jump to publication year"></nav>

<script>
  (function() {
    function processPublications() {
      var container = document.querySelector('.publications-list');
      if (!container || container.dataset.processed) return;

      var ol = container.querySelector('ol.bibliography');
      if (!ol) return;
      var allItems = Array.prototype.slice.call(ol.querySelectorAll('li'));

      allItems.forEach(function(li) {
        var p = li.querySelector('p[data-category]');
        li.setAttribute('data-category', p ? p.getAttribute('data-category') : 'Other');
        li.setAttribute('data-year', p ? p.getAttribute('data-year') || 'Others' : 'Others');
        li.setAttribute('data-first-author', p ? p.getAttribute('data-first-author') || 'false' : 'false');
        li.setAttribute('data-corresponding', p ? p.getAttribute('data-corresponding') || 'false' : 'false');
      });

      ol.remove();
      container.dataset.processed = 'true';

      var state = { category: 'All', role: null };

      function getFiltered() {
        return allItems.filter(function(li) {
          if (state.category !== 'All' && li.getAttribute('data-category') !== state.category) return false;
          if (state.role === 'first' && li.getAttribute('data-first-author') !== 'true') return false;
          if (state.role === 'corresponding' && li.getAttribute('data-corresponding') !== 'true') return false;
          return true;
        });
      }

      function renderFilters() {
        var bar = document.getElementById('pub-filters');
        if (!bar || allItems.length <= 1) return;

        var catCounts = {};
        var catOrder = [];
        var firstCount = 0;
        var corrCount = 0;

        allItems.forEach(function(li) {
          var cat = li.getAttribute('data-category') || 'Other';
          if (!catCounts[cat]) {
            catCounts[cat] = 0;
            catOrder.push(cat);
          }
          catCounts[cat] += 1;
          if (li.getAttribute('data-first-author') === 'true') firstCount += 1;
          if (li.getAttribute('data-corresponding') === 'true') corrCount += 1;
        });

        bar.innerHTML = '';

        function makeChip(label, count, active, onClick) {
          var btn = document.createElement('button');
          btn.type = 'button';
          btn.className = 'pub-filter-btn' + (active ? ' active' : '');
          btn.setAttribute('aria-pressed', String(active));
          btn.textContent = label + ' (' + count + ')';
          btn.addEventListener('click', onClick);
          return btn;
        }

        bar.appendChild(makeChip('All', allItems.length, state.category === 'All' && !state.role, function() {
          state.category = 'All';
          state.role = null;
          apply();
        }));

        if (catOrder.length > 1) {
          catOrder.forEach(function(cat) {
            bar.appendChild(makeChip(cat, catCounts[cat], state.category === cat, function() {
              state.category = state.category === cat ? 'All' : cat;
              apply();
            }));
          });
        }

        if (firstCount > 0 || corrCount > 0) {
          var sep = document.createElement('span');
          sep.className = 'pub-filter-sep';
          sep.setAttribute('aria-hidden', 'true');
          bar.appendChild(sep);

          if (firstCount > 0) {
            bar.appendChild(makeChip('First Author', firstCount, state.role === 'first', function() {
              state.role = state.role === 'first' ? null : 'first';
              apply();
            }));
          }
          if (corrCount > 0) {
            bar.appendChild(makeChip('Corresponding', corrCount, state.role === 'corresponding', function() {
              state.role = state.role === 'corresponding' ? null : 'corresponding';
              apply();
            }));
          }
        }

        bar.hidden = false;
      }

      function renderGroups(items, animateHeadings) {
        container.querySelectorAll('h2.bibliography, ol.bibliography, .pub-empty-state').forEach(function(el) { el.remove(); });

        if (items.length === 0) {
          var empty = document.createElement('p');
          empty.className = 'pub-empty-state';
          empty.textContent = 'No publications match the selected filters.';
          container.appendChild(empty);
          updateYearNav([]);
          return;
        }

        var groups = [];
        var currentYear = null;
        items.forEach(function(li) {
          var year = li.getAttribute('data-year') || 'Others';
          if (year !== currentYear) {
            groups.push({ year: year, items: [] });
            currentYear = year;
          }
          groups[groups.length - 1].items.push(li);
        });

        var counter = 1;
        groups.forEach(function(g) {
          var h2 = document.createElement('h2');
          h2.className = 'bibliography';
          h2.textContent = g.year;
          h2.id = 'pub-year-' + g.year;
          container.appendChild(h2);
          if (animateHeadings && window.registerFadeIn) window.registerFadeIn(h2);

          var newOl = document.createElement('ol');
          newOl.className = 'bibliography';
          newOl.setAttribute('start', counter);
          g.items.forEach(function(li) { newOl.appendChild(li); });
          container.appendChild(newOl);
          counter += g.items.length;
        });

        updateYearNav(groups);
      }

      function updateYearNav(groups) {
        var nav = document.getElementById('pub-year-nav');
        if (!nav) return;
        nav.innerHTML = '';
        groups.forEach(function(g) {
          if (/^\d{4}$/.test(g.year)) {
            var btn = document.createElement('button');
            btn.type = 'button';
            btn.textContent = g.year;
            btn.addEventListener('click', function() {
              var target = document.getElementById('pub-year-' + g.year);
              if (target) target.scrollIntoView({ behavior: 'smooth', block: 'start' });
            });
            nav.appendChild(btn);
          }
        });
      }

      function apply(initial) {
        renderFilters();
        renderGroups(getFiltered(), Boolean(initial));
      }

      apply(true);
    }

    if (document.readyState === 'loading') {
      document.addEventListener('DOMContentLoaded', processPublications);
    } else {
      processPublications();
    }
  })();
</script>
