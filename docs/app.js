import { topics, challenges, flashcards, quiz } from './content.js';

const byId = id => document.getElementById(id);
const editor = byId('editor');
const highlighted = byId('highlight');
const runButton = byId('run');
const status = byId('query-status');
const resultsPanel = byId('results');
const topicSelect = byId('topics');
const metricSelect = byId('metric');
const themeButton = byId('theme');
const currency = new Intl.NumberFormat('en-IE', { style: 'currency', currency: 'EUR' });
const monthName = new Intl.DateTimeFormat('en-IE', { month: 'short', timeZone: 'UTC' });
const storageKey = 'sql-learning-lab-v1';

function element(tag, value, className) {
  const node = document.createElement(tag);
  if (value !== undefined) node.textContent = value;
  if (className) node.className = className;
  return node;
}

function loadProgress() {
  try {
    const stored = JSON.parse(localStorage.getItem(storageKey)) ?? {};
    const solved = Array.isArray(stored.solved) ? stored.solved : [];
    const answers = Array.isArray(stored.answers) ? stored.answers.slice(0, quiz.length) : [];
    return {
      solved: new Set(solved.filter(id => challenges.some(challenge => challenge[0] === id))),
      answers: answers.every((answer, i) => Number.isInteger(answer) && answer >= 0 && answer < quiz[i][1].length)
        ? answers : [],
      theme: ['light', 'dark'].includes(stored.theme) ? stored.theme : 'dark'
    };
  } catch {
    return { solved: new Set(), answers: [], theme: 'dark' };
  }
}

const progress = loadProgress();

function saveProgress() {
  try {
    localStorage.setItem(storageKey, JSON.stringify({
      solved: [...progress.solved], answers: progress.answers, theme: progress.theme
    }));
  } catch {
    byId('storage-note').textContent = 'Browser storage is unavailable. Progress lasts for this session.';
  }
}

function applyTheme() {
  document.documentElement.dataset.theme = progress.theme;
  themeButton.textContent = progress.theme === 'dark' ? 'Light mode' : 'Dark mode';
}

themeButton.addEventListener('click', () => {
  progress.theme = progress.theme === 'dark' ? 'light' : 'dark';
  applyTheme();
  saveProgress();
});
applyTheme();

let worker;
let requestId = 0;
const pending = new Map();

function stopWorker(reason) {
  worker?.terminate();
  worker = undefined;
  for (const job of pending.values()) {
    clearTimeout(job.timeout);
    job.reject(new Error(reason));
  }
  pending.clear();
}

function execute(sql, expected) {
  if (!worker) {
    worker = new Worker('./worker.js');
    worker.addEventListener('message', ({ data }) => {
      const job = pending.get(data.id);
      if (!job) return;
      clearTimeout(job.timeout);
      pending.delete(data.id);
      if (data.error) job.reject(new Error(data.error));
      else job.resolve(data);
    });
    worker.addEventListener('error', () => stopWorker('SQLite could not start. Run the query again or reload the lab.'));
  }
  return new Promise((resolve, reject) => {
    const id = ++requestId;
    const timeout = setTimeout(() => stopWorker('Query timed out. Try a smaller result or run the query again.'), 7000);
    pending.set(id, { resolve, reject, timeout });
    worker.postMessage({ id, sql, expected });
  });
}

const tokenPattern = /(--[^\n]*|\/\*[\s\S]*?\*\/)|('(?:''|[^'])*')|\b(SELECT|FROM|JOIN|OUTER|LEFT|RIGHT|INNER|ON|WHERE|GROUP|BY|ORDER|HAVING|WITH|AS|AND|OR|NOT|IS|IN|CASE|WHEN|THEN|ELSE|END|NULL|COUNT|SUM|AVG|MIN|MAX|DISTINCT|LIMIT|UNION|ALL|COALESCE|NULLIF|ROUND|LAG|OVER|PARTITION|ASC|DESC|DATE|ROW_NUMBER)\b|\b(\d+(?:\.\d+)?)\b/gi;

function updateHighlight() {
  const source = editor.value;
  const fragment = document.createDocumentFragment();
  let end = 0;
  for (const match of source.matchAll(tokenPattern)) {
    fragment.append(source.slice(end, match.index));
    const kind = match.slice(1).findIndex(value => value !== undefined);
    fragment.append(element('span', match[0], ['sql-comment', 'sql-string', 'sql-keyword', 'sql-number'][kind]));
    end = match.index + match[0].length;
  }
  fragment.append(source.slice(end), '\n');
  highlighted.replaceChildren(fragment);
  syncScroll();
}

function syncScroll() {
  highlighted.scrollTop = editor.scrollTop;
  highlighted.scrollLeft = editor.scrollLeft;
}

function setSql(sql) {
  editor.value = sql + '\n';
  editor.scrollTop = 0;
  editor.scrollLeft = 0;
  updateHighlight();
}

function activateTopic() {
  const [, , description, sql] = topics.find(topic => topic[0] === topicSelect.value);
  activeChallenge = undefined;
  setSql(sql);
  byId('topic-detail').textContent = description;
  renderChallenges();
}

editor.addEventListener('input', updateHighlight);
editor.addEventListener('scroll', syncScroll);
editor.addEventListener('keydown', event => {
  if ((event.ctrlKey || event.metaKey) && event.key === 'Enter') {
    event.preventDefault();
    if (!runButton.disabled) runQuery();
  }
});

let selectedChallenge;
let activeChallenge;
let chartRows = [];
let chosenMonth = 3;

const metrics = {
  revenue: ['Revenue', currency.format],
  orders: ['Total orders', value => String(value)],
  completed: ['Completed orders', value => String(value)],
  aov: ['AOV', currency.format]
};

function renderChart() {
  const key = metricSelect.value;
  const [label, format] = metrics[key];
  const max = Math.max(1, ...chartRows.map(row => row[key] ?? 0));
  const buttons = chartRows.map((row, i) => {
    const name = monthName.format(new Date(row.month));
    const value = row[key];
    const button = element('button', undefined, 'bar');
    button.type = 'button';
    button.setAttribute('aria-label', name + ' ' + label + ': ' + (value === null ? 'unavailable' : format(value)));
    button.setAttribute('aria-pressed', String(i === chosenMonth));
    const plot = element('span', undefined, 'bar-plot');
    const fill = element('span', undefined, 'bar-fill');
    fill.style.setProperty('--bar-height', ((value ?? 0) / max * 100) + '%');
    plot.append(fill);
    button.append(plot, element('span', name));
    button.addEventListener('click', () => {
      chosenMonth = i;
      renderChart();
      byId('chart').children[i].focus();
    });
    return button;
  });
  byId('chart').replaceChildren(...buttons);
  const month = chartRows[chosenMonth];
  if (!month) return;
  const value = month[key];
  const date = monthName.format(new Date(month.month));
  byId('chart-detail').textContent = date + ' 2026 · ' + label + ': ' +
    (value === null ? 'Unavailable with no completed orders' : format(value));
}

async function loadSnapshot() {
  try {
    const kpiSql = topics[0][3] + `;
      SELECT ROUND(SUM(CASE WHEN status = 'Completed' THEN order_net END), 2),
             COUNT(*), COUNT(CASE WHEN status = 'Completed' THEN 1 END),
             ROUND(AVG(CASE WHEN status = 'Completed' THEN order_net END), 2)
      FROM order_facts;`;
    const { results } = await execute(kpiSql);
    chartRows = results[0].values.map(([month, orders, completed, revenue, aov]) => ({ month, orders, completed, revenue, aov }));
    byId('kpis').replaceChildren(...Object.entries(metrics).map(([, [label, format]], index) => {
      const card = element('div', undefined, 'kpi');
      card.append(element('strong', format(results[1].values[0][index])), element('span', label));
      return card;
    }));
    renderChart();
  } catch (error) {
    byId('chart-detail').textContent = error.message;
  }
}

function sameResults(actual, reference) {
  if (actual.length !== 1 || reference.length !== 1) return false;
  const [result] = actual;
  const [expected] = reference;
  return !result.truncated && result.columns.length === expected.columns.length &&
    result.values.length === expected.values.length &&
    result.values.every((row, i) => row.every((cell, j) => {
      const goal = expected.values[i][j];
      return typeof cell === 'number' && typeof goal === 'number'
        ? Math.abs(cell - goal) < 0.000001 : cell === goal;
    }));
}

function displayResults(results) {
  resultsPanel.replaceChildren();
  if (!results.length) resultsPanel.append(element('p', 'No result set. Use SELECT to display rows.'));
  for (const [index, result] of results.entries()) {
    const { columns, values, truncated } = result;
    const region = element('div', undefined, 'table-scroll');
    region.tabIndex = 0;
    region.setAttribute('role', 'region');
    region.setAttribute('aria-label', 'Result table ' + (index + 1));
    const table = element('table');
    const caption = element('caption', 'Result set ' + (index + 1), 'sr-only');
    table.append(caption);
    const header = table.createTHead().insertRow();
    for (const name of columns) {
      const cell = element('th', name);
      cell.scope = 'col';
      header.append(cell);
    }
    const body = table.createTBody();
    for (const row of values) {
      const tr = body.insertRow();
      for (const value of row) {
        const cell = tr.insertCell();
        cell.textContent = value === null ? 'NULL' : value instanceof Uint8Array
          ? 'BLOB (' + value.length + ' bytes)' : String(value);
        cell.classList.toggle('is-null', value === null);
      }
    }
    region.append(table);
    resultsPanel.append(region);
    if (!values.length) resultsPanel.append(element('p', 'No rows matched.'));
    if (truncated) resultsPanel.append(element('p', 'Showing the first 200 rows.'));
  }
}

async function runQuery() {
  const sql = editor.value.trim();
  if (!sql) {
    status.textContent = 'Enter a query.';
    return;
  }
  if (sql.length > 40000) {
    status.textContent = 'Keep queries under 40,000 characters.';
    return;
  }
  runButton.disabled = true;
  status.textContent = 'Running…';
  const challenge = activeChallenge;
  try {
    const { results, goal } = await execute(sql, challenge?.[5]);
    displayResults(results);
    const rows = results.reduce((total, result) => total + result.values.length, 0);
    let message = rows + (rows === 1 ? ' row shown' : ' rows shown');
    if (challenge && goal) {
      if (sameResults(results, goal)) {
        progress.solved.add(challenge[0]);
        saveProgress();
        renderChallenges();
        message += ' · Challenge passed';
      } else {
        message += ' · Check columns, values and row order';
      }
    }
    status.textContent = message;
  } catch (error) {
    resultsPanel.replaceChildren(element('p', error.message, 'error'));
    status.textContent = 'Query error';
  } finally {
    runButton.disabled = false;
  }
}

function renderChallenges() {
  byId('progress').max = challenges.length;
  byId('progress').value = progress.solved.size;
  byId('progress-label').textContent = progress.solved.size + ' of ' + challenges.length + ' solved';
  const container = byId('challenges');
  const focused = container.contains(document.activeElement) ? document.activeElement.dataset.challenge : undefined;
  container.replaceChildren(...challenges.map(challenge => {
    const [id, level, title] = challenge;
    const button = element('button', undefined, 'challenge');
    button.type = 'button';
    button.dataset.challenge = id;
    button.setAttribute('aria-pressed', String(challenge === selectedChallenge));
    button.append(element('span', level + (progress.solved.has(id) ? ' · Solved' : '')), element('strong', title));
    button.addEventListener('click', () => {
      selectedChallenge = challenge;
      byId('challenge-title').textContent = title;
      byId('challenge-prompt').textContent = challenge[3];
      byId('challenge-detail').hidden = false;
      setAnswer(false);
      byId('challenge-title').focus();
      renderChallenges();
    });
    return button;
  }));
  if (focused) [...container.children].find(button => button.dataset.challenge === focused)?.focus();
}

function setAnswer(visible) {
  const answer = byId('answer');
  answer.hidden = !visible;
  answer.textContent = visible ? selectedChallenge[5] : '';
  byId('reveal').textContent = visible ? 'Hide answer' : 'Reveal answer';
  byId('reveal').setAttribute('aria-expanded', String(visible));
}

byId('reveal').addEventListener('click', () => setAnswer(byId('answer').hidden));
byId('challenge-start').addEventListener('click', () => {
  activeChallenge = selectedChallenge;
  topicSelect.value = 'challenge';
  byId('topic-detail').textContent = activeChallenge[3];
  setSql(activeChallenge[4]);
  editor.focus();
});

let flashIndex = 0;
function renderFlash(answer = false) {
  const [question, response] = flashcards[flashIndex];
  byId('flash-count').textContent = (flashIndex + 1) + ' / ' + flashcards.length;
  byId('flash-question').textContent = question;
  byId('flash-answer').textContent = response;
  byId('flash-answer').hidden = !answer;
  byId('flash-reveal').textContent = answer ? 'Hide answer' : 'Show answer';
  byId('flash-reveal').setAttribute('aria-expanded', String(answer));
}

byId('flash-reveal').addEventListener('click', () => renderFlash(byId('flash-answer').hidden));
byId('flash-prev').addEventListener('click', () => {
  flashIndex = (flashIndex - 1 + flashcards.length) % flashcards.length;
  renderFlash();
});
byId('flash-next').addEventListener('click', () => {
  flashIndex = (flashIndex + 1) % flashcards.length;
  renderFlash();
});

function renderQuiz() {
  const current = quiz[progress.answers.length];
  const score = progress.answers.filter((answer, i) => answer === quiz[i][2]).length;
  byId('quiz-score').textContent = score + ' correct / ' + progress.answers.length + ' answered';
  byId('quiz-submit').hidden = !current;
  const fieldset = byId('quiz-options');
  const legend = byId('quiz-question');
  legend.textContent = current ? (progress.answers.length + 1) + '. ' + current[0]
    : 'Quiz complete · ' + score + ' of ' + quiz.length + ' correct';
  fieldset.replaceChildren(legend);
  if (!current) return;
  current[1].forEach((option, i) => {
    const input = element('input');
    input.type = 'radio';
    input.name = 'answer';
    input.value = i;
    input.required = true;
    const label = element('label');
    label.append(input, option);
    fieldset.append(label);
  });
}

byId('quiz').addEventListener('submit', event => {
  event.preventDefault();
  const current = quiz[progress.answers.length];
  const answer = new FormData(event.currentTarget).get('answer');
  if (!current || answer === null) return;
  const choice = Number(answer);
  progress.answers.push(choice);
  saveProgress();
  renderQuiz();
  byId('quiz-feedback').textContent = (choice === current[2] ? 'Correct. ' : 'Review this one. ') + current[3];
  (byId('quiz-options').querySelector('input') ?? byId('quiz-reset')).focus();
});

byId('quiz-reset').addEventListener('click', () => {
  progress.answers = [];
  saveProgress();
  renderQuiz();
  byId('quiz-feedback').textContent = 'Quiz restarted.';
});

for (const [id, label] of topics) topicSelect.append(new Option(label, id));
const challengeOption = new Option('Active challenge', 'challenge');
challengeOption.disabled = true;
challengeOption.hidden = true;
topicSelect.append(challengeOption);
topicSelect.addEventListener('change', activateTopic);
metricSelect.addEventListener('change', renderChart);
runButton.addEventListener('click', runQuery);
byId('reset').addEventListener('click', () => {
  if (runButton.disabled) return;
  if (activeChallenge) setSql(activeChallenge[4]);
  else activateTopic();
  resultsPanel.replaceChildren();
  status.textContent = 'Editor reset. Run a query to display rows.';
});

activateTopic();
renderFlash();
renderQuiz();
loadSnapshot();
runQuery();
