<template>
  <div :style="mainDiv">
    <a-row :style="parentDiv">
      <a-col :span="16" :style="childDiv1"></a-col>
      <a-col :span="8" :style="childDiv2"></a-col>
    </a-row>
  </div>
</template>

<script lang="ts">
import { defineComponent } from 'vue'
import type { CSSProperties } from 'vue'

export default defineComponent({
  setup() {
    const mainDiv: CSSProperties = {
      backgroundColor: 'green',
      height: '100vh'
    }

    const parentDiv: CSSProperties = {
      height: '100%'
    }
    const childDiv1: CSSProperties = {
      backgroundColor: 'blue',
      height: '50%'
    }
    const childDiv2: CSSProperties = {
      backgroundColor: 'magenta',
      height: '50%'
    }

    return {
      mainDiv,
      parentDiv,
      childDiv1,
      childDiv2
    }
  }
})
</script>
