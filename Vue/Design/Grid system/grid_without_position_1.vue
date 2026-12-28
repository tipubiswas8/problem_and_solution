<template>
  <a-row :style="parentDiv">
    <a-col :span="16" :style="childDiv"> </a-col>
    <a-col :span="8" :style="childDiv2">
      <a-row :style="grandChildDiv">
        <a-col :span="12" :style="grandGrandChildDiv1"></a-col>
        <a-col :span="12" :style="grandGrandChildDiv2"></a-col>
      </a-row>
    </a-col>
  </a-row>
</template>

<script lang="ts">
import { defineComponent } from 'vue'
import type { CSSProperties } from 'vue'

export default defineComponent({
  setup() {
    const parentDiv: CSSProperties = {
      backgroundColor: 'green',
      height: '100vh',
      width: '100%'
    }
    const childDiv: CSSProperties = {
      backgroundColor: 'blue',
      height: '50%'
    }
    const childDiv2: CSSProperties = {
      backgroundColor: 'red',
      height: '50%'
    }
    const grandChildDiv: CSSProperties = {
      backgroundColor: 'yellow',
      height: '50%'
    }
    const grandGrandChildDiv1: CSSProperties = {
      backgroundColor: 'white',
      height: '75%',
      top: '10%'
    }
    const grandGrandChildDiv2: CSSProperties = {
      backgroundColor: 'pink',
      height: '25%',
      top: '75%'
    }

    return {
      parentDiv,
      childDiv,
      childDiv2,
      grandChildDiv,
      grandGrandChildDiv1,
      grandGrandChildDiv2
    }
  }
})
</script>
