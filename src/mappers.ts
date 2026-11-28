// แปลงแถวจาก MySQL (snake_case) ให้เป็นรูปแบบเดียวกับ src/types.ts ของฝั่ง Frontend
import type { Row } from './db';
import { dateOnly, shortTime, thaiDateTime, timeHM } from './util';

const s = (v: unknown) => (v === null || v === undefined ? undefined : String(v));

export const ROOM_SELECT = `
  SELECT r.*, res.id AS resident_id, res.name AS resident_name,
         res.phone AS resident_phone, res.check_in_date AS resident_check_in
  FROM rooms r
  LEFT JOIN residents res ON res.room_id = r.id AND res.is_active = 1`;

export const mapRoom = (r: Row) => ({
  id: String(r.id),
  roomNumber: r.room_number,
  floor: r.floor,
  building: r.building,
  type: r.type,
  price: r.price,
  status: r.status,
  airConditioner: !!r.air_conditioner,
  residentId: s(r.resident_id),
  residentName: r.resident_name ?? undefined,
  phone: r.resident_phone || undefined,
  checkInDate: r.resident_check_in ? dateOnly(r.resident_check_in) : undefined,
});

export const RESIDENT_SELECT = `
  SELECT res.*, r.room_number
  FROM residents res LEFT JOIN rooms r ON r.id = res.room_id`;

export const mapResident = (r: Row) => ({
  id: String(r.id),
  studentId: r.student_id ?? '',
  name: r.name,
  gender: r.gender ?? '',
  faculty: r.faculty,
  roomNumber: r.room_number ?? '',
  phone: r.phone,
  email: r.email,
  checkInDate: dateOnly(r.check_in_date),
  contractEndDate: dateOnly(r.contract_end_date),
  emergencyContact: r.emergency_contact,
});

export const BILL_SELECT = `
  SELECT b.*, r.room_number FROM bills b JOIN rooms r ON r.id = b.room_id`;

export const mapBill = (b: Row) => ({
  id: String(b.id),
  month: b.bill_month,
  roomNumber: b.room_number,
  residentName: b.resident_name,
  rentAmount: b.rent_amount,
  waterPrev: b.water_prev,
  waterCurr: b.water_curr,
  waterUnitRate: b.water_unit_rate,
  waterTotal: b.water_total,
  elecPrev: b.elec_prev,
  elecCurr: b.elec_curr,
  elecUnitRate: b.elec_unit_rate,
  elecTotal: b.elec_total,
  commonFee: b.common_fee,
  grandTotal: b.grand_total,
  status: b.status,
  slipUrl: b.slip_url ?? undefined,
  paidAt: thaiDateTime(b.paid_at),
});

export const REPAIR_SELECT = `
  SELECT t.*, r.room_number FROM repair_tickets t JOIN rooms r ON r.id = t.room_id`;

export const mapRepair = (t: Row) => ({
  id: String(t.id),
  ticketNo: t.ticket_no ?? '',
  roomNumber: t.room_number,
  residentName: t.resident_name,
  category: t.category,
  title: t.title,
  description: t.description,
  priority: t.priority,
  status: t.status,
  reportedAt: thaiDateTime(t.reported_at) ?? '',
  technician: t.technician ?? undefined,
  completedAt: thaiDateTime(t.completed_at),
});

export const PARCEL_SELECT = `
  SELECT p.*, r.room_number FROM parcels p JOIN rooms r ON r.id = p.room_id`;

export const mapParcel = (p: Row) => ({
  id: String(p.id),
  roomNumber: p.room_number,
  carrier: p.carrier,
  trackingNumber: p.tracking_number,
  arrivedAt: thaiDateTime(p.arrived_at) ?? '',
  status: p.status,
  pickedUpAt: thaiDateTime(p.picked_up_at),
});

export const NOTICE_SELECT = `
  SELECT n.*, (SELECT COUNT(*) FROM notice_reads nr WHERE nr.notice_id = n.id) AS read_count
  FROM notices n`;

export const mapNotice = (n: Row) => ({
  id: String(n.id),
  title: n.title,
  message: n.message ?? undefined,
  type: n.type,
  target: n.target,
  sentAt: thaiDateTime(n.sent_at) ?? '',
  readCount: Number(n.read_count),
  totalRecipients: n.total_recipients,
});

export const CONV_SELECT = `
  SELECT c.*, res.name AS resident_name, res.faculty, res.phone, r.room_number
  FROM chat_conversations c
  JOIN residents res ON res.id = c.resident_id
  LEFT JOIN rooms r ON r.id = res.room_id`;

export const mapConversation = (c: Row) => ({
  id: String(c.id),
  roomNumber: c.room_number ?? '',
  residentId: String(c.resident_id),
  residentName: c.resident_name,
  faculty: c.faculty,
  phone: c.phone,
  lastMessage: c.last_message,
  lastTime: shortTime(c.last_time),
  unreadCountForAdmin: c.unread_count_admin,
  unreadCountForResident: c.unread_count_resident,
  category: c.category,
  status: c.status,
});

export const mapMessage = (m: Row, roomNumber: string) => ({
  id: String(m.id),
  roomNumber,
  sender: m.sender,
  senderName: m.sender_name,
  text: m.text,
  timestamp: String(m.created_at).replace(' ', 'T') + '+07:00',
  timeFormatted: timeHM(m.created_at),
  isRead: !!m.is_read,
  imageUrl: m.image_url ?? undefined,
  category: m.category ?? undefined,
});

/** หมวดของข้อความ (ภาษาอังกฤษ) -> หมวดของห้องแชท (ภาษาไทย) */
export const CHAT_CATEGORY_TH: Record<string, string> = {
  repair: 'แจ้งซ่อม',
  parcel: 'พัสดุ',
  billing: 'การเงิน',
  key: 'กุญแจ/การเข้าห้อง',
  general: 'ทั่วไป',
};
