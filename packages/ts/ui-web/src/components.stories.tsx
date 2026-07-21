import type { Meta, StoryObj } from "@storybook/react";
import { useState } from "react";
import {
  ApAsyncState,
  ApButton,
  ApDialog,
  ApEmptyState,
  ApErrorState,
  ApIconButton,
  ApOfflineState,
  ApPageShell,
  ApPermissionState,
  ApSelect,
  ApSheet,
  ApStateBadge,
  ApTextField,
  ApToast,
  ApTrustNotice
} from "./components.js";

const Gallery = () => {
  const [open, setOpen] = useState(false);
  const [sheetOpen, setSheetOpen] = useState(false);
  return (
    <ApPageShell eyebrow="SYNTHETIC_NON_PRODUCTION" title="Calm Wonder component gallery">
      <div style={{ display: "grid", gap: "2rem" }}>
        <div style={{ display: "flex", flexWrap: "wrap", gap: "1rem" }}>
          <ApButton>Tiếp tục</ApButton>
          <ApButton tone="secondary">Quay lại</ApButton>
          <ApButton disabled>Đã tắt</ApButton>
          <ApButton loading>Đang tải</ApButton>
          <ApIconButton label="Đóng minh hoạ">×</ApIconButton>
          <ApStateBadge>Development only</ApStateBadge>
        </div>
        <ApTextField label="Nhãn minh hoạ" hint="Dữ liệu tổng hợp, không gửi đi." />
        <ApSelect
          label="Lựa chọn minh hoạ"
          defaultValue="calm"
          options={[
            { label: "Bình tĩnh", value: "calm" },
            { label: "Rõ ràng", value: "clear" }
          ]}
        />
        <ApTrustNotice>
          Đây là fixture kỹ thuật. Không có tài khoản hoặc dữ liệu thật.
        </ApTrustNotice>
        <ApToast>Thay đổi minh hoạ đã được ghi nhận cục bộ.</ApToast>
        <ApAsyncState status="loading" />
        <ApAsyncState status="error" error="Synthetic async error" />
        <ApEmptyState
          title="Chưa có dữ liệu"
          description="Không có bản ghi tổng hợp trong fixture này."
        />
        <ApErrorState title="Có thể thử lại" description="Lỗi phục hồi tổng hợp trong fixture." />
        <ApOfflineState
          title="Đang ngoại tuyến"
          description="Thử lại khi kết nối cục bộ sẵn sàng."
        />
        <ApPermissionState title="Cần quyền" description="Quyền chỉ được mô phỏng trong gallery." />
        <div style={{ display: "flex", flexWrap: "wrap", gap: "1rem" }}>
          <ApButton onClick={() => setOpen(true)}>Mở dialog</ApButton>
          <ApButton tone="secondary" onClick={() => setSheetOpen(true)}>
            Mở sheet
          </ApButton>
        </div>
        <ApDialog
          open={open}
          onOpenChange={setOpen}
          title="Dialog minh hoạ"
          description="Không thực hiện command hoặc ghi dữ liệu."
        >
          <ApButton onClick={() => setOpen(false)}>Đóng</ApButton>
        </ApDialog>
        <ApSheet
          open={sheetOpen}
          onOpenChange={setSheetOpen}
          title="Sheet minh hoạ"
          description="Nội dung xác định, không ghi dữ liệu."
        >
          <ApButton onClick={() => setSheetOpen(false)}>Đóng</ApButton>
        </ApSheet>
      </div>
    </ApPageShell>
  );
};

const meta = {
  title: "Foundation/Calm Wonder Gallery",
  component: Gallery,
  parameters: { layout: "fullscreen" }
} satisfies Meta<typeof Gallery>;

export default meta;
type Story = StoryObj<typeof meta>;

export const Default: Story = {};
