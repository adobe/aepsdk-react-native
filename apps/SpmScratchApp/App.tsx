/**
 * @format
 */

import { useCallback, useEffect, useState } from 'react';
import {
  Button,
  SafeAreaView,
  ScrollView,
  StyleSheet,
  Text,
  View,
} from 'react-native';
import {
  Identity,
  Lifecycle,
  LogLevel,
  MobileCore,
  Signal,
} from '@adobe/react-native-aepcore';

type Result = { name: string; ok: boolean; value: string };
type Check = { name: string; run: () => Promise<unknown> };

// Run in order: initialize must come first, version checks follow.
const CHECKS: Check[] = [
  {
    name: 'MobileCore.initialize',
    run: async () => {
      MobileCore.setLogLevel(LogLevel.DEBUG);
      await MobileCore.initialize({});
      // No appId in this scratch app; Identity needs a config state to return an ECID.
      MobileCore.updateConfiguration({
        'global.privacy': 'optedin',
        'experienceCloud.org': 'scratch@AdobeOrg',
      });
      return 'ok';
    },
  },
  { name: 'MobileCore.extensionVersion', run: () => MobileCore.extensionVersion() },
  { name: 'Identity.extensionVersion', run: () => Identity.extensionVersion() },
  { name: 'Lifecycle.extensionVersion', run: () => Lifecycle.extensionVersion() },
  { name: 'Signal.extensionVersion', run: () => Signal.extensionVersion() },
  {
    name: 'Lifecycle.lifecycleStart',
    run: async () => {
      Lifecycle.lifecycleStart({ source: 'spm-scratch' });
      return 'called';
    },
  },
  { name: 'Identity.getExperienceCloudId', run: () => Identity.getExperienceCloudId() },
  {
    name: 'MobileCore.trackAction',
    run: async () => {
      MobileCore.trackAction('spmScratchAction', { key: 'value' });
      return 'called';
    },
  },
  {
    name: 'Lifecycle.lifecyclePause',
    run: async () => {
      Lifecycle.lifecyclePause();
      return 'called';
    },
  },
];

async function runCheck(check: Check): Promise<Result> {
  try {
    const value = String(await check.run());
    console.log(`[SpmScratch] ${check.name}: ${value}`);
    return { name: check.name, ok: value.length > 0, value };
  } catch (e) {
    console.log(`[SpmScratch] ${check.name}: ERROR ${e}`);
    return { name: check.name, ok: false, value: `ERROR: ${e}` };
  }
}

function App() {
  const [results, setResults] = useState<Result[]>([]);

  const runChecks = useCallback(async () => {
    setResults([]);
    const out: Result[] = [];
    for (const check of CHECKS) {
      out.push(await runCheck(check));
      setResults([...out]);
    }
  }, []);

  useEffect(() => {
    runChecks();
  }, [runChecks]);

  const passed = results.filter(r => r.ok).length;

  return (
    <SafeAreaView style={styles.container}>
      <ScrollView contentContainerStyle={styles.content}>
        <Text style={styles.title}>Core SDK checks</Text>
        <Text style={styles.summary} testID="summary">
          {`${passed}/${CHECKS.length} checks passed`}
        </Text>
        <Button title="Run again" onPress={runChecks} />
        <View style={styles.list}>
          {results.map(r => (
            <Text
              key={r.name}
              style={[styles.row, r.ok ? styles.ok : styles.fail]}
              testID={r.name}>
              {r.ok ? 'OK  ' : 'FAIL'} {r.name}: {r.value}
            </Text>
          ))}
        </View>
      </ScrollView>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1 },
  content: { padding: 16 },
  title: { fontSize: 20, fontWeight: '600', marginBottom: 4 },
  summary: { fontSize: 14, marginBottom: 8 },
  list: { marginTop: 12 },
  row: { fontSize: 14, marginBottom: 6 },
  ok: { color: '#1a7f37' },
  fail: { color: '#cf222e' },
});

export default App;
