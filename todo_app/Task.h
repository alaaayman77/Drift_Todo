//
//  Task.h
//  todo_app
//
//  Created by Alaa Ayman on 27/04/2026.
//


 #ifndef Task_h
#define Task_h
#import <Foundation/Foundation.h>

@interface Task : NSObject
@property NSString *taskId;
@property NSString *title;
@property NSString *desc;
@property NSInteger priority;
@property NSInteger status; // 0=Todo, 1=InProgress, 2=Done
@property NSDate *createdAt;

- (instancetype)initWithTitle:(NSString *)title
                         desc:(NSString *)desc
                     priority:(NSInteger)priority
                       status:(NSInteger)status;

- (NSDictionary *)toDictionary;
+ (Task *)fromDictionary:(NSDictionary *)dict;

@end

#endif
