import React, { useEffect, useReducer, useState } from 'react';
import {
  AppState,
  ScrollView,
  KeyboardAvoidingView,
  Platform,
  Text,
  View,
} from 'react-native';
import { SafeAreaProvider, SafeAreaView } from 'react-native-safe-area-context';
import { StatusBar } from 'expo-status-bar';
import { requireOptionalNativeModule } from 'expo';
import * as SecureStore from 'expo-secure-store';
import { Action, s } from './src/ui';
import { getRandomBytesAsync } from 'expo-crypto';
import { prove } from './src/proof';
import { Wallet, Diagnostics, fee } from './src/core';
import { Recovery } from './src/Recovery';
import { Transfer } from './src/Transfer';
import { Room } from './src/Room';
import { Stream } from './src/Stream';
import { Browser } from './src/Browser';

const power = requireOptionalNativeModule<{ isLowPower(): boolean | null }>(
  'DevicePower',
);
const key = 'nemo.demo.pending.v1';
const vault = {
  read: () => SecureStore.getItemAsync(key),
  write: (data: string) =>
    SecureStore.setItemAsync(key, data, {
      keychainAccessible: SecureStore.WHEN_UNLOCKED_THIS_DEVICE_ONLY,
    }),
  clear: () => SecureStore.deleteItemAsync(key),
};
const tabs = ['钱包', '消息', '语音', '网页', '诊断'];
export default function App() {
  const [wallet] = useState(
    () =>
      new Wallet(
        vault,
        () => new Promise<void>((r) => setTimeout(r, 1300)),
        async (ticket, changed) =>
          prove(ticket, fee, await getRandomBytesAsync(32), changed),
      ),
  );
  const [failures, report] = useReducer((n) => n + 1, 0);
  const [tab, show] = useState(0);
  const [saving, setPower] = useState(() => power?.isLowPower());
  const [seen, visit] = useState(false);
  const [, refresh] = useReducer((n) => n + 1, 0);
  const [metrics] = useState(() => new Diagnostics());
  function update(op: () => unknown) {
    const start = performance.now();
    const task = op();
    refresh();
    void Promise.resolve(task).then(() => {
      metrics.record(wallet.phase, performance.now() - start);
      refresh();
    });
  }
  useEffect(() => {
    update(() => wallet.restore());
    const sub = AppState.addEventListener('change', (v) => {
      if (v === 'active') setPower(power?.isLowPower());
      if (v === 'background') {
        wallet.reset();
        refresh();
      }
    });
    return () => sub.remove();
  }, [wallet]);
  return (
    <SafeAreaProvider>
      <SafeAreaView style={s.page}>
        <StatusBar style="light" />
        <KeyboardAvoidingView
          style={{ flex: 1 }}
          behavior={Platform.OS === 'ios' ? 'padding' : undefined}
        >
          <View style={{ padding: 16, gap: 12 }}>
            <Text style={s.accent}>
              NEMO / MOBILE LAB ·{' '}
              {saving == null
                ? '未加载电源模块'
                : saving
                  ? '低电量模式'
                  : '标准模式'}
            </Text>
            <View style={s.row}>
              {tabs.map((text, i) => (
                <Action
                  key={text}
                  text={text}
                  active={tab === i}
                  on={() => {
                    show(i);
                    if (i === 1) visit(true);
                  }}
                />
              ))}
            </View>
          </View>
          {tab === 0 && (
            <Recovery onFailure={report}>
              <Transfer wallet={wallet} update={update} />
            </Recovery>
          )}
          {seen && (
            <View style={{ flex: 1, display: tab === 1 ? 'flex' : 'none' }}>
              <Recovery onFailure={report}>
                <Stream saving={!!saving} />
              </Recovery>
            </View>
          )}
          {tab === 2 && (
            <Recovery onFailure={report}>
              <Room />
            </Recovery>
          )}
          {tab === 3 && (
            <Recovery onFailure={report}>
              <Browser />
            </Recovery>
          )}
          {tab === 4 && (
            <ScrollView contentContainerStyle={s.stack}>
              <Text style={s.accent}>页面渲染异常 {failures}</Text>
              <Text style={s.hero}>异常状态采样 {metrics.errors}</Text>
              <Text style={s.body}>
                最近 30 次本地钱包操作 ·
                包含模拟等待时间。仅保留阶段和耗时，退出进程清空。
              </Text>
              {metrics.events.map((e, i) => (
                <View key={i} style={s.row}>
                  <Text style={s.accent}>{e.phase}</Text>
                  <Text style={s.body}>{e.ms} ms</Text>
                </View>
              ))}
            </ScrollView>
          )}
        </KeyboardAvoidingView>
      </SafeAreaView>
    </SafeAreaProvider>
  );
}
