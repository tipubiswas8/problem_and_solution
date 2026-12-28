<template>
  <div :style="mainDiv">
    <a-row :style="parentRow">
      <a-col :span="16" :style="parentCol1"></a-col>
      <a-col :span="8" :style="parentCol2">
        <a-row :style="childRow1">
          <a-col :span="10" :style="childCol1"></a-col>
          <a-col :span="7" :style="childCol2"></a-col>
          <a-col :span="7" :style="childCol3">
            <a-row :style="grandChildRow1">
              <a-col :style="grandChildCol1"></a-col>
              <a-col :style="grandChildCol2"></a-col>
              <a-col :style="grandChildCol3">
                <a-row>
                  <a-col :style="grandGrandChildCol1"></a-col>
                </a-row>
              </a-col>
            </a-row>
          </a-col>
        </a-row>
      </a-col>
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
    const parentRow: CSSProperties = {
      height: '100%'
    }
    const parentCol1: CSSProperties = {
      backgroundColor: 'blue',
      height: '50%'
    }
    const parentCol2: CSSProperties = {
      backgroundColor: 'magenta',
      height: '50%'
    }
    const childRow1: CSSProperties = {
      backgroundColor: 'orange',
      height: '80%'
    }
    const childCol1: CSSProperties = {
      backgroundColor: 'red',
      height: '40%'
    }
    const childCol2: CSSProperties = {
      backgroundColor: 'white',
      height: '50%'
    }
    const childCol3: CSSProperties = {
      backgroundColor: 'black',
      height: '60%'
    }

    const grandChildRow1: CSSProperties = {
      position: 'relative',
      backgroundColor: 'yellow',
      height: '80%'
    }
    const grandChildCol1: CSSProperties = {
      position: 'absolute',
      backgroundColor: 'red',
      height: '40%',
      width: '40%',
      top: '30%'
    }
    const grandChildCol2: CSSProperties = {
      position: 'absolute',
      backgroundColor: 'white',
      height: '50%',
      width: '30%',
      left: '40%',
      bottom: '25%'
    }
    const grandChildCol3: CSSProperties = {
      position: 'absolute',
      backgroundColor: 'lightblue',
      height: '60%',
      width: '30%',
      right: '0%',
      bottom: '20%'
    }

    const grandGrandChildCol1: CSSProperties = {
      position: 'absolute',
      backgroundColor: 'pink',
      height: '20%',
      width: '40%',
      left: '40%',
      top: '20%',
      borderRadius: '50%'
    }

    return {
      mainDiv,
      parentRow,
      parentCol1,
      parentCol2,
      childRow1,
      childCol1,
      childCol2,
      childCol3,
      grandChildRow1,
      grandChildCol1,
      grandChildCol2,
      grandChildCol3,
      grandGrandChildCol1
    }
  }
})
</script>
