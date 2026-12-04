(() => {
  const players = new Map();

  function showError(video, message) {
    const container = video.parentElement;
    if (!container) {
      video.title = message;
      return;
    }

    container.style.position = 'relative';
    let overlay = container.querySelector('[data-streamhub-error]');
    if (!overlay) {
      overlay = document.createElement('div');
      overlay.dataset.streamhubError = 'true';
      Object.assign(overlay.style, {
        position: 'absolute',
        inset: '0',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        padding: '24px',
        color: '#ffffff',
        background: 'rgba(0, 0, 0, 0.76)',
        textAlign: 'center',
        font: '14px sans-serif',
        pointerEvents: 'none',
      });
      container.appendChild(overlay);
    }
    overlay.textContent = message;
  }

  function clearError(video) {
    video.parentElement?.querySelector('[data-streamhub-error]')?.remove();
  }

  window.StreamHubHls = {
    mount(elementId, sourceUrl) {
      const video = document.getElementById(elementId);
      if (!video) return;

      this.unmount(elementId);
      video.dataset.streamError = '';

      if (window.Hls && window.Hls.isSupported()) {
        const player = new window.Hls({
          enableWorker: true,
          lowLatencyMode: true,
          manifestLoadingTimeOut: 15000,
          levelLoadingTimeOut: 15000,
          fragLoadingTimeOut: 20000,
        });

        player.on(window.Hls.Events.ERROR, (_event, data) => {
          if (!data.fatal) return;
          video.dataset.streamError = data.details || 'stream_error';

          if (data.details === 'manifestIncompatibleCodecsError') {
            showError(video, 'Ce flux utilise des codecs non pris en charge par ce navigateur.');
            player.destroy();
            return;
          }

          if (data.type === window.Hls.ErrorTypes.NETWORK_ERROR) {
            player.startLoad();
          } else if (data.type === window.Hls.ErrorTypes.MEDIA_ERROR) {
            player.recoverMediaError();
          } else {
            showError(video, 'Flux indisponible : vérifiez la connexion ou la disponibilité régionale.');
            player.destroy();
          }
        });

        player.on(window.Hls.Events.MANIFEST_PARSED, () => clearError(video));
        player.loadSource(sourceUrl);
        player.attachMedia(video);
        players.set(elementId, player);
        return;
      }

      if (video.canPlayType('application/vnd.apple.mpegurl')) {
        video.src = sourceUrl;
      } else {
        video.dataset.streamError = 'hls_not_supported';
        showError(video, 'La lecture HLS n’est pas prise en charge par ce navigateur.');
      }
    },

    unmount(elementId) {
      const player = players.get(elementId);
      if (player) {
        player.destroy();
        players.delete(elementId);
      }
    },
  };
})();
