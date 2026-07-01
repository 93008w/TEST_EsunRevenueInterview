<script setup>
import { computed, onMounted, ref, watch } from 'vue';
import { fetchMonthlyRevenues } from './api/monthlyRevenues';

const companyCode = ref('');
const records = ref([]);
const loading = ref(false);
const errorMessage = ref('');
const hint = ref('初次進入頁面會自動查詢全部資料。');

const totalCount = computed(() => records.value.length);
const displayedRows = computed(() => records.value.map((record) => ({
  ...record,
  moMChangePercentText: formatPercent(record.moMChangePercent),
  yoYChangePercentText: formatPercent(record.yoYChangePercent),
  cumulativeChangePercentText: formatPercent(record.cumulativeChangePercent)
})));

watch(companyCode, (value) => {
  hint.value = value.trim()
    ? `目前準備查詢公司代號：${value.trim()}`
    : '公司代號空白時會查詢全部資料。';
});

onMounted(() => {
  search();
});

async function search() {
  loading.value = true;
  errorMessage.value = '';

  try {
    records.value = await fetchMonthlyRevenues(companyCode.value.trim());
  } catch (error) {
    errorMessage.value = error instanceof Error ? error.message : '查詢時發生未知錯誤';
  } finally {
    loading.value = false;
  }
}

function clearAndSearchAll() {
  companyCode.value = '';
  search();
}

function formatNumber(value) {
  return value === null || value === undefined ? '-' : Number(value).toLocaleString('zh-TW');
}

function formatPercent(value) {
  return value === null || value === undefined ? '-' : `${Number(value).toFixed(2)}%`;
}
</script>

<template>
  <main class="page-shell">
    <section class="hero">
      <p class="eyebrow">上市公司每月營業收入彙總表</p>
      <h1>營收資料查詢</h1>
      <p class="description">輸入公司代號查詢指定上市公司營收，也可以清空條件查看全部資料。</p>
    </section>

    <section class="query-card">
      <form class="query-form" v-on:submit.prevent="search">
        <label for="companyCode">公司代號</label>
        <input
          id="companyCode"
          v-model="companyCode"
          v-bind:disabled="loading"
          type="text"
          placeholder="例如：2330"
        />
        <button type="submit" v-bind:disabled="loading">查詢</button>
        <button type="button" class="ghost" v-on:click="clearAndSearchAll" v-bind:disabled="loading">全部資料</button>
      </form>

      <p class="hint">{{ hint }}</p>
      <p v-show="loading" class="status">資料載入中...</p>
      <p v-if="errorMessage" class="error">{{ errorMessage }}</p>
    </section>

    <section class="summary-grid">
      <article class="summary-card">
        <span>查詢筆數</span>
        <strong>{{ totalCount }}</strong>
      </article>
      <article class="summary-card muted">
        <span>百分比欄位</span>
        <strong>四捨五入至小數第 2 位</strong>
      </article>
    </section>

    <section class="table-card">
      <div class="table-header">
        <h2>查詢結果</h2>
        <span v-if="!loading">共 {{ totalCount }} 筆</span>
      </div>

      <div v-if="displayedRows.length > 0" class="table-wrap">
        <table>
          <thead>
            <tr>
              <th>出表日期</th>
              <th>資料年月</th>
              <th>公司代號</th>
              <th>公司名稱</th>
              <th>產業別</th>
              <th>當月營收</th>
              <th>上月營收</th>
              <th>去年當月營收</th>
              <th>上月比較增減</th>
              <th>去年同月增減</th>
              <th>當月累計營收</th>
              <th>去年累計營收</th>
              <th>前期比較增減</th>
              <th>備註</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="row in displayedRows" v-bind:key="row.id">
              <td>{{ row.reportDate }}</td>
              <td>{{ row.dataMonth }}</td>
              <td class="company-code">{{ row.companyCode }}</td>
              <td>{{ row.companyName }}</td>
              <td>{{ row.industry }}</td>
              <td>{{ formatNumber(row.currentMonthRevenue) }}</td>
              <td>{{ formatNumber(row.previousMonthRevenue) }}</td>
              <td>{{ formatNumber(row.previousYearMonthRevenue) }}</td>
              <td v-bind:class="{ positive: row.moMChangePercent > 0, negative: row.moMChangePercent < 0 }">
                {{ row.moMChangePercentText }}
              </td>
              <td v-bind:class="{ positive: row.yoYChangePercent > 0, negative: row.yoYChangePercent < 0 }">
                {{ row.yoYChangePercentText }}
              </td>
              <td>{{ formatNumber(row.currentMonthCumulativeRevenue) }}</td>
              <td>{{ formatNumber(row.previousYearCumulativeRevenue) }}</td>
              <td v-bind:class="{ positive: row.cumulativeChangePercent > 0, negative: row.cumulativeChangePercent < 0 }">
                {{ row.cumulativeChangePercentText }}
              </td>
              <td class="remark">{{ row.remark || '-' }}</td>
            </tr>
          </tbody>
        </table>
      </div>

      <div v-else-if="!loading" class="empty-state">
        查無資料，請調整公司代號後重新查詢。
      </div>
    </section>
  </main>
</template>
