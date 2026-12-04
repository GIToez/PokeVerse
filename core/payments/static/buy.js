(function () {
  'use strict';
  var config = JSON.parse(document.getElementById('config').textContent);
  var status = document.getElementById('status');
  var pack = null;
  var done = false;
  // The page's own error (expired link, PayPal refused the order...), so PayPal's generic
  // onError doesn't hide it.
  var lastError = '';

  function show(text, kind) {
    status.textContent = text || '';
    status.className = 'status' + (kind ? ' ' + kind : '');
  }

  function post(path, body) {
    return fetch(path, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(body)
    }).then(function (response) {
      return response.json().catch(function () { return {}; }).then(function (data) {
        if (!response.ok) {
          throw new Error(data.error || 'Something went wrong. Try again.');
        }
        return data;
      });
    });
  }

  Array.prototype.forEach.call(document.querySelectorAll('.pack'), function (button) {
    button.addEventListener('click', function () {
      if (done) {
        return;
      }
      pack = button.getAttribute('data-pack');
      Array.prototype.forEach.call(document.querySelectorAll('.pack'), function (other) {
        other.classList.toggle('selected', other === button);
      });
      show('');
    });
  });

  function buttons() {
    window.paypal.Buttons({
      style: { layout: 'vertical', color: 'gold', shape: 'rect', label: 'pay' },
      onClick: function (data, actions) {
        if (!pack) {
          show('Choose a pack first.', 'error');
          return actions.reject();
        }
        return actions.resolve();
      },
      createOrder: function () {
        show('');
        lastError = '';
        return post('/api/orders', { t: config.token, pack: pack }).then(function (data) {
          return data.id;
        }).catch(function (error) {
          lastError = error.message;
          show(error.message, 'error');
          throw error;
        });
      },
      onApprove: function (data, actions) {
        show('Adding your orbs...');
        return post('/api/capture', { t: config.token, orderID: data.orderID }).then(function (result) {
          if (result.restart) {
            show(result.message, 'error');
            return actions.restart();
          }
          if (typeof result.balance === 'number') {
            document.getElementById('balance').textContent = result.balance.toLocaleString('en-US');
          }
          if (result.ok && !result.pending) {
            done = true;
            document.getElementById('paypal-buttons').style.display = 'none';
            document.getElementById('packs').classList.add('done');
          }
          show(result.message, result.ok ? 'ok' : 'error');
        }).catch(function (error) {
          show(error.message, 'error');
        });
      },
      onCancel: function () {
        show('Payment cancelled. Nothing was charged.');
      },
      onError: function (err) {
        var text = lastError || 'PayPal could not start the payment. Reload the page and try again.';
        if (!lastError && err && err.message) {
          text += ' (PayPal: ' + String(err.message).slice(0, 200) + ')';
        }
        lastError = '';
        show(text, 'error');
      }
    }).render('#paypal-buttons').catch(function () {
      show('PayPal could not show its buttons. Reload the page and try again.', 'error');
    });
  }

  // PayPal's script reports a bad setting (client id, currency) by throwing when it runs, so keep the first
  // error it throws to show on the page.
  var sdkError = '';
  window.addEventListener('error', function (event) {
    if (!sdkError && event.filename && event.filename.indexOf('paypal.com') !== -1) {
      sdkError = String(event.message || '').replace(/^Uncaught (Error: )?/, '');
    }
  });

  var sdk = document.createElement('script');
  sdk.src = config.sdk;
  if (config.nonce) {
    sdk.setAttribute('data-csp-nonce', config.nonce);
    sdk.nonce = config.nonce;
  }
  sdk.onload = function () {
    if (!window.paypal || !window.paypal.Buttons) {
      show('PayPal could not be loaded. Reload the page and try again.' + (sdkError ? ' (PayPal: ' + sdkError + ')' : ''), 'error');
      return;
    }
    buttons();
  };
  sdk.onerror = function () {
    show('PayPal could not be loaded. Check your connection and reload the page.', 'error');
  };
  document.head.appendChild(sdk);
})();
