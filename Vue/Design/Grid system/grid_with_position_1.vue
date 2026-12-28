<template>
  <a-row :style="parentDiv">
    <a-col :span="16" :style="childDiv"> </a-col>
    <a-col :span="8" :style="childDiv2">
      <a-row :style="grandChildDiv">
        <a-col :style="grandGrandChildDiv1"></a-col>
        <a-col :style="grandGrandChildDiv2"></a-col>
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
      position: 'relative',
      backgroundColor: 'yellow',
      height: '50%',
    }
    const grandGrandChildDiv1: CSSProperties = {
      position: 'absolute', // Absolutely position within the containing div
      backgroundColor: 'white',
      height: '75%',
      width: '50%', // Occupy half of the column
      left: '0',
      top: '10%'
    }
    const grandGrandChildDiv2: CSSProperties = {
      position: 'absolute', // Absolutely position within the containing div
      backgroundColor: 'magenta',
      height: '25%',
      width: '50%', // Occupy the other half of the column
      right: '0',
      bottom: '10%'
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
