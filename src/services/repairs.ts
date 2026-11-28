import { z } from 'zod';
import { one, run } from '../db';
import { REPAIR_SELECT } from '../mappers';

export const repairCategory = z.enum([
  'ระบบประปา/ห้องน้ำ', 'ระบบไฟฟ้า/ไฟส่องสว่าง', 'เครื่องปรับอากาศ', 'เฟอร์นิเจอร์/ประตูหน้าต่าง', 'อินเทอร์เน็ต',
]);
export const repairPriority = z.enum(['ด่วนมาก', 'ปกติ', 'รอได้']);

export const newRepairSchema = z.object({
  category: repairCategory,
  title: z.string().trim().min(1, 'กรุณากรอกหัวข้อ').max(200),
  description: z.string().trim().max(2000).default(''),
  priority: repairPriority.default('ปกติ'),
});
export type NewRepair = z.infer<typeof newRepairSchema>;

export async function createRepair(
  roomId: number,
  resident: { id: number | null; name: string },
  data: NewRepair,
) {
  const res = await run(
    `INSERT INTO repair_tickets (room_id, resident_id, resident_name, category, title, description, priority)
     VALUES (?, ?, ?, ?, ?, ?, ?)`,
    [roomId, resident.id, resident.name, data.category, data.title, data.description, data.priority],
  );
  await run('UPDATE repair_tickets SET ticket_no = ? WHERE id = ?', [`RP-${String(res.insertId).padStart(5, '0')}`, res.insertId]);
  return (await one(`${REPAIR_SELECT} WHERE t.id = ?`, [res.insertId]))!;
}
