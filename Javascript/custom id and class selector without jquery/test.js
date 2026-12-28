

function className(className) {
  var elements = document.querySelectorAll('.' + className);
  return {
    tipuStyle: function (property, value = '') {
      elements.forEach(function (item) {
        item.style[property] = value;
      });
    },
    tipuAttr: function (attr, value = '') {
      elements.forEach(function (item) {
        item[attr] = value;
      });
    },

    tipuOn: function (event, callback) {
      if (event === 'click') {
        elements.forEach(function (item) {
          item.onclick = callback;
        });
      }
      if (event === 'onmouseover') {
        elements.forEach(function (item) {
          item.onmouseover = callback;
        });
      }
    },
  }
}

function idName(idName) {
  var element = document.getElementById(idName);
  return {
    tipuStyle: function (property, value = '') {
      element.style[property] = value;
    },
    tipuAttr: function (attr, value = '') {
      element[attr] = value;
    },
    tipuOn: function (event, callback) {
      if (event === 'click') {
        element.onclick = callback;
      }
      if (event === 'onmouseover') {
        element.onmouseover = callback;
      }
    },
  }
}