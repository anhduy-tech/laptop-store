(function () {
  'use strict';

  const fileInput = document.getElementById('imageFile');
  const deleteInput = document.querySelector('[data-delete-image]');
  const removeButton = document.querySelector('[data-toggle-image-removal]');
  const preview = document.querySelector('[data-current-image]');
  if (!fileInput || !deleteInput || !preview) return;

  let previewUrl = null;
  const initialPreview = preview.innerHTML;

  function showSelectedImage(file) {
    if (previewUrl) URL.revokeObjectURL(previewUrl);
    if (!file) {
      preview.innerHTML = initialPreview;
      previewUrl = null;
      return;
    }
    previewUrl = URL.createObjectURL(file);
    preview.innerHTML = '';
    const image = document.createElement('img');
    image.src = previewUrl;
    image.alt = 'Ảnh vừa chọn';
    const label = document.createElement('span');
    label.textContent = 'Ảnh sẽ tải lên';
    preview.append(image, label);
  }

  fileInput.addEventListener('change', function () {
    const file = fileInput.files && fileInput.files[0];
    if (file) {
      deleteInput.value = 'false';
      if (removeButton) {
        removeButton.setAttribute('aria-pressed', 'false');
        removeButton.textContent = 'Xóa ảnh hiện tại';
      }
      preview.classList.remove('product-image-marked-delete');
    }
    showSelectedImage(file);
  });

  if (removeButton) {
    removeButton.addEventListener('click', function () {
      const removing = removeButton.getAttribute('aria-pressed') !== 'true';
      removeButton.setAttribute('aria-pressed', String(removing));
      removeButton.textContent = removing ? 'Giữ ảnh hiện tại' : 'Xóa ảnh hiện tại';
      deleteInput.value = String(removing);
      if (removing) {
        fileInput.value = '';
        showSelectedImage(null);
        preview.classList.add('product-image-marked-delete');
      } else {
        preview.classList.remove('product-image-marked-delete');
      }
    });
  }
})();
