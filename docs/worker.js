importScripts('./vendor/sql.js/sql-wasm.js');

const engine = initSqlJs({
  locateFile: filename => new URL('./vendor/sql.js/' + filename, self.location.href).href
});
const loadSeed = path => fetch(path).then(response => {
  if (!response.ok) throw new Error('The sample dataset could not be loaded.');
  return response.text();
});

const seed = Promise.all([loadSeed('./seed.sql'), loadSeed('./payments.sql'), loadSeed('./retail-close.sql')])
  .then(schemas => schemas.join('\n\n'));

function readResults(db, sql) {
  const results = [];
  let statementCount = 0;
  for (const statement of db.iterateStatements(sql)) {
    if (++statementCount > 8) throw new Error('Run up to eight SQL statements at a time.');
    const columns = statement.getColumnNames();
    const values = [];
    if (!columns.length) {
      statement.step();
      continue;
    }
    while (values.length < 201 && statement.step()) values.push(statement.get());
    results.push({ columns, values: values.slice(0, 200), truncated: values.length > 200 });
  }
  return results;
}

self.onmessage = async ({ data: { id, sql, expected } }) => {
  let db;
  try {
    const [SQLite, schema] = await Promise.all([engine, seed]);
    db = new SQLite.Database();
    db.run(schema);
    const results = readResults(db, sql);
    let goal;
    if (expected) {
      const reference = new SQLite.Database();
      try {
        reference.run(schema);
        goal = readResults(reference, expected);
      } finally {
        reference.close();
      }
    }
    self.postMessage({ id, results, goal });
  } catch (error) {
    self.postMessage({ id, error: error.message });
  } finally {
    db?.close();
  }
};
