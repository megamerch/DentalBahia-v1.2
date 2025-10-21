# Storage Buckets Configuration

## Overview
The application uses Supabase Storage with three buckets for different purposes.

## Buckets

### 1. `public-files` (Public Access)
**Purpose:** Store publicly accessible files like website images, service photos, marketing materials

**Access:**
- Read: Public (anyone can access)
- Write: Authenticated users only

**Usage Examples:**
- Website service card images
- General clinic files that need to be shared publicly
- Marketing materials

**Get Public URL:**
```typescript
import { getPublicFileUrl } from '../lib/storage';

const url = getPublicFileUrl('services/image.jpg');
// Returns: https://mgbmtdttakzrqrwmpzqv.supabase.co/storage/v1/object/public/public-files/services/image.jpg
```

### 2. `private-files` (Private Access)
**Purpose:** Store private patient files and sensitive documents

**Access:**
- Read: Authenticated users only
- Write: Authenticated users only

**Usage Examples:**
- Patient medical records
- X-rays and diagnostic images
- Confidential patient documents

**Get Signed URL (expires in 1 hour):**
```typescript
import { getPrivateFileUrl } from '../lib/storage';

const url = await getPrivateFileUrl('patients/12345/xray.jpg');
// Returns temporary signed URL valid for 1 hour
```

### 3. `patient-photos` (Legacy)
**Purpose:** Legacy bucket for patient photos (being phased out)

**Access:**
- Read/Write: Authenticated users only

## File Upload Examples

### Upload to Public Bucket
```typescript
import { uploadToPublicBucket } from '../lib/storage';

const file = // ... File object
const path = `services/my-service-${Date.now()}.jpg`;
const { path: uploadedPath, error } = await uploadToPublicBucket(path, file);

if (!error) {
  const publicUrl = getPublicFileUrl(uploadedPath);
  // Use publicUrl in your database
}
```

### Upload to Private Bucket
```typescript
import { uploadToPrivateBucket } from '../lib/storage';

const file = // ... File object
const path = `patients/${patientId}/${Date.now()}_${file.name}`;
const { path: uploadedPath, error } = await uploadToPrivateBucket(path, file);
```

## Database Integration

### General Files (Public)
```sql
INSERT INTO general_files (
  file_name,
  file_type,
  file_size,
  storage_path,  -- path in public-files bucket
  category
) VALUES (...);
```

### Patient Files (Private)
```sql
INSERT INTO patient_files (
  patient_id,
  file_name,
  file_type,
  file_size,
  storage_path,  -- path in private-files bucket
  category
) VALUES (...);
```

## Admin Interface

### Files Module
- **Patient Files Tab:** Manages files in `private-files` bucket
- **General Files Tab:** Manages files in `public-files` bucket
- **Copy URL Button:** Available for general files (public URLs)
- **Bulk Upload:** Supports uploading multiple files at once

### Website Services Module
- **Image Upload:** Uploads service images to `public-files` bucket
- **URL Field:** Can paste external URLs or use uploaded images
- **Preview:** Shows image preview before saving

## Security

### RLS Policies
All tables have proper Row Level Security policies:
- Public can read active `website_service_cards`
- Authenticated users can manage all admin data
- Storage policies enforce authentication for uploads
- Public bucket allows public reads for website images

### Storage Policies
- `public-files`: Public read, authenticated write
- `private-files`: Authenticated read/write
- All uploads require authentication
- No anonymous uploads allowed

## Environment Variables
```
VITE_SUPABASE_URL=https://mgbmtdttakzrqrwmpzqv.supabase.co
VITE_SUPABASE_ANON_KEY=your_anon_key_here
```

## Migration Applied
The storage buckets and RLS policies were created via migration:
`20251021_fix_rls_and_create_storage_buckets.sql`

## Large File Upload Configuration (DICOM Files)

### Issue: File Size Limit Errors
If you encounter "The object exceeded the maximum allowed size" error when uploading large DICOM files, follow these steps:

### 1. Supabase Project Settings
1. Go to your Supabase Dashboard
2. Navigate to **Settings** > **Storage**
3. Update **"File upload size limit"** based on your plan:
   - **Free Plan**: Maximum 50MB
   - **Pro Plan**: Up to 5GB
   - **Team/Enterprise**: Custom limits

### 2. Plan Requirements
Storage limits by plan:
- **Free**: 1GB storage, 2GB bandwidth/month, **50MB max upload**
- **Pro**: 8GB storage, 50GB bandwidth/month, **5GB max upload**
- **Team**: 50GB storage, 250GB bandwidth/month, **5GB max upload**
- **Enterprise**: Custom limits

**IMPORTANT**: To upload DICOM files larger than 50MB, upgrade to Pro plan or higher.

### 3. DICOM Files Bucket Configuration
The `dicom-files` bucket is configured with:
- **File size limit**: NULL (unlimited within plan constraints)
- **Allowed MIME types**: `application/zip`, `application/x-zip-compressed`, `application/octet-stream`
- **Access**: Private (authenticated users only)

### 4. Automatic Resumable Uploads
The Supabase client automatically uses resumable uploads for files larger than 6MB, which provides:
- Progress tracking
- Automatic retry on network failures
- Ability to pause and resume uploads

### 5. Troubleshooting Upload Errors

**Error: "The object exceeded the maximum allowed size"**
- Check your Supabase plan (Free = 50MB max, Pro = 5GB max)
- Verify file size before upload
- Upgrade plan if needed
- Compress files more efficiently

**Error: "Request timeout"**
- Check internet connection stability
- Try during off-peak hours
- Split very large files if possible

**Error: "Storage quota exceeded"**
- Check Project Settings > Usage
- Delete old/unused files
- Upgrade storage capacity

### 6. Best Practices for Large DICOM Files
1. **Compress efficiently**: Use optimal ZIP compression
2. **Monitor size**: Application shows file size in upload modal
3. **Stable connection**: Ensure reliable internet for large uploads
4. **Batch processing**: Upload multiple smaller files rather than one huge file
5. **Test first**: Try a small file to verify configuration

### 7. Verification Steps
To verify your setup:
1. Go to Supabase Dashboard > **Project Settings** > **Usage**
2. Check **Storage** section for current usage and limits
3. Check **Bandwidth** section for transfer limits
4. Test upload with a small ZIP file first

### 8. Support
If issues persist:
- Contact Supabase support via dashboard
- Provide error messages and file sizes
- Mention your current plan
- Request temporary limit increase if on Enterprise plan
